$ErrorActionPreference='Stop'
function Read-Code($path){return [IO.File]::ReadAllText((Join-Path $pwd $path))}
function Find-Java($name){$files=@(git ls-files "common/src/main/*/$name.java" "smarttubetv/src/main/*/$name.java");if($files.Count -ne 1){throw "Missing $name"};return $files[0]}
$r=Read-Code (Find-Java RemoteController)
$frag=Read-Code (Find-Java PlaybackFragment)
$start=$r.IndexOf('case Command.TYPE_SEEK:')
$cases=$r.Substring($start,$r.IndexOf('case Command.TYPE_VOLUME:',$start)-$start)
$start=$r.IndexOf('private void foregroundForTransport()')
$guard=$r.Substring($start,$r.IndexOf('private void movePlayerToForeground()',$start)-$start)
if($cases -match 'moveAppToForeground' -or $cases -match 'movePlayerToForeground' -or $frag -notmatch 'super.dispatchSeekTo' -or ([regex]::Matches($frag,'foregroundForMediaControl\(\);')).Count -ne 4){throw 'Callback regression'}
$java=@'
class TransportTest {
 boolean enabled,player,front;
 int wakes,actions,replies;
 static class Command {
  static final int TYPE_SEEK=0,TYPE_PLAY=1,TYPE_PAUSE=2,TYPE_NEXT=3,TYPE_PREVIOUS=4,TYPE_GET_STATE=5;
  long getCurrentTimeMs(){return 42;}
 }
 static class RemoteControlService { static final int STATE_PLAYING=1,STATE_PAUSED=2; }
 static class VideoLoaderController {}
 TransportTest mRemoteControlData=this;
 TransportTest getPlayer(){return player?this:null;}
 TransportTest getViewManager(){return this;}
 TransportTest getMainController(){return player?this:null;}
 TransportTest getController(Class<?> c){return this;}
 boolean isForegroundOnTransportEnabled(){return enabled;}
 boolean isPlayerInForeground(){return front;}
 void movePlayerToForeground(){wakes++;}
 void openNewVideo(Object o){wakes++;}
 Object getVideo(){return this;}
 Object getLastVideo(){return this;}
 void loadNext(){actions++;}
 void loadPrevious(){actions++;}
 void showOverlay(boolean x){}
 void setPositionMs(long t){actions++;}
 void postSeek(long t){}
 void setPlayWhenReady(boolean x){actions++;}
 boolean isPlaying(){return true;}
 void postPlayState(int s){}
 void postStartPlaying(Object o,int state){replies++;}
 __GUARD__
 void apply(int k){Command command=new Command();switch(k){
 __CASES__
 }}
 public static void main(String[] args){
  int count=0;
  for(int flags=0;flags<8;flags++)for(int k=0;k<6;k++){
   TransportTest t=new TransportTest();t.enabled=(flags&1)!=0;t.player=(flags&2)!=0;t.front=(flags&4)!=0;
   t.apply(k);
   int wakes=k!=5&&t.enabled&&(!t.player||!t.front)?1:0;
   if(t.replies!=(k==5?1:0)||t.wakes!=wakes||t.actions!=(k!=5&&t.player?1:0))throw new AssertionError(flags+" "+k);
   count++;
  }
  System.out.println(count+" transport/state cases passed");
 }
}
'@
$java=$java.Replace('__GUARD__',$guard).Replace('__CASES__',$cases)
$testFile=Join-Path $env:TEMP ([Guid]::NewGuid().ToString()+'.java')
[IO.File]::WriteAllText($testFile,$java)
& java $testFile
if($LASTEXITCODE){throw 'Transport tests failed'}

Remove-Item -LiteralPath $testFile