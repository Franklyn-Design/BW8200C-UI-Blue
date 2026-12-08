"""Loopback-only reviewer. Input and pixels belong to the same native Qt Quick view."""
import argparse, json, os, sys, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from concurrent.futures import Future
from threading import Thread
os.environ.setdefault("QT_QPA_PLATFORM","offscreen")
os.environ.setdefault("QT_QUICK_BACKEND","software")
from PyQt5.QtCore import QObject,QUrl,QPoint,QPointF,Qt,QBuffer,QByteArray,QIODevice,pyqtSignal,pyqtSlot,qVersion
from PyQt5.QtWidgets import QApplication
from PyQt5.QtQuick import QQuickView
from PyQt5.QtGui import QInputMethodEvent,QWheelEvent,QTextDocument
from PyQt5.QtTest import QTest
from PyQt5.QtPrintSupport import QPrinter
from tempfile import TemporaryDirectory

BASE=Path(__file__).resolve().parent
parser=argparse.ArgumentParser()
parser.add_argument("--port",type=int,default=8255)
parser.add_argument("--video",type=Path)
args=parser.parse_args()
qt=QApplication([])
view=QQuickView()
for name,value in [("startupScreen","boot"),("startupLanguage","zh"),("startupVideo",QUrl.fromLocalFile(str(args.video.resolve())) if args.video else QUrl())]:
    view.rootContext().setContextProperty(name,value)
view.setResizeMode(QQuickView.SizeRootObjectToView)
view.setSource(QUrl.fromLocalFile(str(BASE.parent/"qml/Main.qml")))
if view.status()!=QQuickView.Ready:sys.exit("Qt Quick startup failed")
root=view.rootObject();view.show()
routes=root.property("titles").toVariant()
routes.update(selftestPass="自检通过（示例）",selftestFail="自检失败（示例）")

class Bridge(QObject):
    work=pyqtSignal(object,object)
    def __init__(self):
        super().__init__();self.work.connect(self.act,Qt.QueuedConnection);self.grabs={};self.print_id=0;self.report=b""
    @pyqtSlot(str)
    def print_report(self,text):
        with TemporaryDirectory() as tmp:
            file=Path(tmp)/"report.pdf";printer=QPrinter(QPrinter.HighResolution)
            printer.setOutputFormat(QPrinter.PdfFormat);printer.setOutputFileName(str(file))
            doc=QTextDocument();doc.setPlainText(text);doc.print_(printer);self.report=file.read_bytes()
        self.print_id+=1
    def act(self,data,result):
        try:
            kind=data["kind"]
            if kind=="frame":
                capture=root.grabToImage()
                if not capture:raise ValueError("Qt capture unavailable")
                self.grabs[result]=capture
                def ready():
                    raw=QByteArray();buf=QBuffer(raw);buf.open(QIODevice.WriteOnly)
                    capture.image().save(buf,"JPEG",89)
                    p=root.property("page")
                    if p=="selftest" and root.property("result"):p+="Pass" if root.property("result")=="pass" else "Fail"
                    result.set_result((bytes(raw),p,root.property("locale"),self.print_id));self.grabs.pop(result,None)
                capture.ready.connect(ready);return
            if kind=="route" and data["value"] in routes:root.navigate(data["value"])
            elif kind=="lang" and data["value"] in ("zh","en"):root.setProperty("locale",data["value"])
            elif kind in ("press","release","move","wheel"):
                pos=QPoint(min(1279,max(0,int(data["x"]))),min(799,max(0,int(data["y"]))))
                if kind=="press":QTest.mousePress(view,Qt.LeftButton,pos=pos)
                elif kind=="release":QTest.mouseRelease(view,Qt.LeftButton,pos=pos)
                elif kind=="move":QTest.mouseMove(view,pos)
                else:
                    delta=max(-720,min(720,int(-data["dy"])))
                    event=QWheelEvent(QPointF(pos),QPointF(pos),QPoint(0,delta),QPoint(0,delta),Qt.NoButton,Qt.NoModifier,Qt.ScrollUpdate,False)
                    qt.sendEvent(view,event)
            elif kind in ("key","text"):
                value=str(data["value"])[:256]
                keys={"Backspace":Qt.Key_Backspace,"Delete":Qt.Key_Delete,"Tab":Qt.Key_Tab,"Enter":Qt.Key_Return,"Escape":Qt.Key_Escape,"ArrowLeft":Qt.Key_Left,"ArrowRight":Qt.Key_Right,"ArrowUp":Qt.Key_Up,"ArrowDown":Qt.Key_Down," ":Qt.Key_Space}
                if kind=="key" and value in keys:QTest.keyClick(view,keys[value])
                elif kind=="text" or len(value)==1:
                    target=view.activeFocusObject()
                    if target:
                        event=QInputMethodEvent();event.setCommitString(value);qt.sendEvent(target,event)
            else:raise ValueError("Unknown input")
            result.set_result(True)
        except Exception as e:result.set_exception(e)
bridge=Bridge();root.printRequested.connect(bridge.print_report)

class Handler(BaseHTTPRequestHandler):
    def log_message(self,*args):pass
    def valid_host(self):return self.headers.get("Host") in ("127.0.0.1:"+str(server.server_port),"localhost:"+str(server.server_port))
    def reply(self,mime,body=b"",extra=None,status=200):
        self.send_response(status);self.send_header("Content-Type",mime);self.send_header("Content-Length",str(len(body)));self.send_header("Cache-Control","no-store")
        for key,val in (extra or {}).items():self.send_header(key,str(val))
        self.end_headers();self.wfile.write(body)
    def dispatch(self,data):
        f=Future();bridge.work.emit(data,f);return f.result(5)
    def do_GET(self):
        if not self.valid_host():return self.send_error(403)
        path=self.path.split("?",1)[0]
        if path=="/":return self.reply("text/html; charset=utf-8",(BASE/"index.html").read_bytes())
        if path=="/routes":return self.reply("application/json",json.dumps(routes).encode())
        if path=="/frame":
            try:
                pic,page,lang,num=self.dispatch({"kind":"frame"})
                return self.reply("image/jpeg",pic,{"X-Screen":page,"X-Lang":lang,"X-Print":num})
            except (BrokenPipeError,ConnectionResetError):return
            except TimeoutError:return self.send_error(503)
        if path=="/report.pdf" and bridge.report:return self.reply("application/pdf",bridge.report)
        if path=="/favicon.ico":return self.reply("image/x-icon",status=204)
        self.send_error(404)
    def do_POST(self):
        if self.path!="/input" or not self.valid_host() or self.headers.get("X-Qt-Preview")!="1" or self.headers.get("Origin") not in (None,"http://"+self.headers["Host"]):return self.send_error(403)
        try:
            n=int(self.headers.get("Content-Length",0))
            if n<1 or n>4096:return self.send_error(413)
            self.dispatch(json.loads(self.rfile.read(n)));self.reply("text/plain",b"OK")
        except (ValueError,KeyError,TypeError):self.send_error(400)
server=ThreadingHTTPServer(("127.0.0.1",args.port),Handler)
Thread(target=server.serve_forever,daemon=True).start()
print("Qt "+qVersion()+"  http://127.0.0.1:"+str(server.server_port),flush=True)
sys.exit(qt.exec_())
