import QtQuick 2.12
import QtMultimedia 5.12
Item {
    id:videoPage;property bool expanded:false
    Rectangle{anchors.fill:parent;color:"#153554"}
    MediaPlayer{id:player;source:app.mediaSource;onError:toast(errorString);volume:.5}
    VideoOutput{anchors.fill:parent;anchors.bottomMargin:expanded?0:124;source:player}
    Label{anchors.centerIn:parent;visible:!String(app.mediaSource);text:tr("暂未载入视频");size:27;color:"white"}
    MouseArea{anchors.fill:parent;visible:expanded;onClicked:expanded=false}
    Row{x:14;y:682;spacing:12;visible:!expanded;Repeater{model:["播放/暂停","音量 +","音量 -","下一曲","上一曲","停止","全屏"];Key{width:168;height:88;label:tr(modelData);symbol:["play","volume","volume","next","prev","stop","full"][index]
        onTapped:{if(index===6){expanded=true;return}if(!String(app.mediaSource)){toast("暂未载入视频");return}if(index===0){if(player.playbackState===MediaPlayer.PlayingState)player.pause();else player.play()}else if(index===1||index===2)player.volume=Math.max(0,Math.min(1,player.volume+(index===1?.1:-.1)));else if(index===5)player.stop();else toast("暂无其他视频")}
    }}}
}
