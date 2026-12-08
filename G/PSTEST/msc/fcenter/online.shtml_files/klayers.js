<!--// <![CDATA[
// Ad Muncher helper script: do not remove without removing all references to this in the below page (eg: everything containing "zwy" or "zwb")
// Original URL: http://www.fcenter.ru/_js/klayers.js
function zwyWdn(){return false;};
function zwyb(a,b,c,d){zwyWgp(a);zwyWbn();return zwyWfw(b);};
function zwyWpp(a){zwyWppa=a;if(a)zwyWorgsti("zwyWppa=0;",500);};
function zwybModalDialog(a,b,c){zwyWgp(a);zwyWbn();return zwyWfw();};
function zwyWj(){if(zwyWolp){zwyWqn=zwyWqnbu;zwyWolp=0;};return true;};
function zwybModelessDialog(a,b,c){zwyWgp(a);zwyWbn();return zwyWfw();};
function zwyWpl(a,b,c){while(a.indexOf(b)!=-1)a=a.replace(b,c);return a;};
function zwyWtry(a,z){if(zwyWtryk())eval("try{"+a+"}catch(e){};");else eval(a);};
function zwyc(){zwyWqn=zwyWqnbu=10;zwyWorgsti("zwyWqn=zwyWqnbu=0;",500);return;};
function zwyWfcs(z){zwyWfcsr=0;if(z){zwyWfcsrz=z;zwyWtry("zwyWfcsr=zwyWfcsd();");};return zwyWfcsr;};
function zwyWfc(a,z){for(var i=0;i<a.length;i++)if(a[i].name==z||zwyWfc(a[i].frames,z))return 1;return 0;};
function zwb(z){if(typeof(z.location)!="undefined"||typeof(z.blur)=="undefined")return false;return z.blur();};
function zwyf(z){if(typeof(z.location)!="undefined"||typeof(z.focus)=="undefined")return false;return z.focus();};
function zwyTimeout(a,b){if(((!zwyWqn&&!zwyWa)||zwyWppa||zwyWul)&&typeof(a)=="string")return zwyWorgsti("zwyWpp(1);"+a+";zwyWpp(0);",b);return zwyWorgsti(a,b);};
function zwyInterval(a,b){if(((!zwyWqn&&!zwyWa)||zwyWppa||zwyWul)&&typeof(a)=="string")return zwyWorgsin("zwyWpp(1);"+a+";zwyWpp(0);",b);return zwyWorgsin(a,b);};
function zwyWbn(){if(zwyWd&&zwyWm){if(zwyWb){zwyWc="s";zwyWb+=", "+zwyWm;}else{zwyWc="";zwyWb=zwyWm;};zwyWi="Popup"+zwyWc+" on page blocked by Ad Muncher: "+zwyWb;zwyWu();};};
function zwyWox(){var x;if(typeof(zwyWffad)!="undefined"&&!zwyWffadd){if(zwyWkou)zwyWul=1;zwyWffadd=1;if(typeof(zwyWffad)=="function")x=zwyWffad();else eval(zwyWffad);zwyWul=0;};return x;};
function zwyWModalDialog(a,b,c){if(zwyWck(a,b))return zwyWfw();if(zwyWqn)zwyWqn-=1;if(c)return showModalDialog(a,b,c);else if(b)return showModalDialog(a,b);else return showModalDialog(a);};
function zwyWs(a){if((typeof(a.target)!="undefined"&&typeof(a.action)!="undefined"&&a.target&&zwyWnw(a.target)&&zwyWck(a.action))||typeof(a.submit)=="undefined")return false;return a.submit();};
function zwyWt(a){if((zwyWqn||zwyWa)&&!zwyWppa&&!zwyWul){if(zwyWqn)zwyWqn-=1;return alert(a);};if(a&&zwyWd){zwyWi="Alert message blocked by Ad Muncher: "+zwyWpl(a,"\n"," ");zwyWu();};return false;};
function zwyWModelessDialog(a,b,c){if(zwyWck(a,b))return zwyWfw();if(zwyWqn)zwyWqn-=1;if(c)return showModelessDialog(a,b,c);else if(b)return showModelessDialog(a,b);else return showModelessDialog(a);};
function zwyWsp(a,z){if(a.split)return a.split(z);var j,c,s,n,b,e;j=b=0;c=on.length;s=new Array();a+=z;n=a.length;while(b<n){e=z?a.indexOf(z,b):b+1;s[j++]=a.substring(b,e);b=e+c;};return s.length=j,s;};
function zwyWu(a){zwyWi=zwyWpl(zwyWpl(zwyWi.substring(0,1024),'"',"<~am~`"),"<~am~`",'\\"');zwyWir='defaultStatus="'+zwyWi+'";';if(!zwyWss){zwyWss=1;zwyWorgsin("eval(zwyWir);",3000);};zwyWorgsti("eval(zwyWir);",1000);};
function zwyWe(){zwyWa=0;zwyWqnbu=zwyWqn;zwyWqn=0;zwyWolp=1;zwyWorgsti("zwyWa=1;",1000);if(typeof(zwyWff)!="undefined"&&!zwyWffd){zwyWffd=1;if(typeof(zwyWff)=="function")zwyWff();else eval(zwyWff);};zwyWqn=zwyWqnbu;zwyWolp=0;zwyWx();};
function zwyWnw(a){zwyWagt=navigator.userAgent.toLowerCase();if(a!="_self"&&a!="_top"&&a!="_main"&&a!="_parent"&&!zwyWfcs(a)&&((zwyWagt.indexOf("msie")==-1||zwyWagt.indexOf("opera")!=-1)||(a!="_search"&&a!="_media")))return 1;return 0;};
function zwyWobx(){var x;if(typeof(zwyWffreunload)!="undefined"&&!zwyWffreunloadd){if(zwyWkou)zwyWul=1;zwyWffreunloadd=1;if(typeof(zwyWffreunload)=="function")x=zwyWffreunload();else eval(zwyWffreunload);zwyWffreunloadd=0;zwyWul=0;};return x;};
function zwyWtryk(){var b=navigator.userAgent.toLowerCase();var c=parseInt(navigator.appVersion);if((b.indexOf("mozilla")!=-1&&b.indexOf("compatible")== -1&&c>=5)||(b.indexOf("opera")!=-1&&c>=6)||(b.indexOf("msie")!=-1&&c>=4))return 1;return 0;};
function zwyWfcsd(){var v=self;if(zwyWfc(v.frames,zwyWfcsrz)||(typeof(v.name)!="undefined"&&v.name==zwyWfcsrz))return 1;while(v!=v.parent){v=v.parent;if(zwyWfc(v.frames,zwyWfcsrz)||(typeof(v.name)!="undefined"&&v.name==zwyWfcsrz))return 1;};return 0;};
function zwyWmc(){if(typeof(document.layers)!="undefined")document.captureEvents(Event.KeyDown|Event.MouseUp|Event.Blur|Event.KeyPress|Event.Move|Event.Click|Event.KeyUp|Event.Reset|Event.Change|Event.Load|Event.Resize|Event.DblClick|Event.MouseDown|Event.Select|Event.DragDrop|Event.MouseMove|Event.Submit|Event.Error|Event.MouseOut|Event.Unload|Event.Focus|Event.MouseOver);document.onmousedown=zwyWr;return 0;};
function zwyWck(a,b){if(!zwyWul&&!zwyWppa&&(zwyWro||zwyWqn||zwyWa||(b&&!zwyWnw(b)))){return 0;};zwyWgp(a);var l,s,c;for(i in zwyWpmx){l=0;s=zwyWsp(zwyWpmx[i],"*");for(z in s){c=zwyWn.indexOf(s[z],l);if(c==-1){l=0;break;};l=c;};if(l)return 0;};zwyWbn();if(zwyWrp){zwyWrpi5=zwyWrpi4;zwyWrpi4=zwyWrpi3;zwyWrpi3=zwyWrpi2;zwyWrpi2=zwyWrpi1;zwyWrpi1=new Image();zwyWrpi1.src="http://www.admuncher.com/cgi-bin/pr.pl?p="+escape(zwyWm)+"&s="+escape(document.location.href)+"&r="+escape(document.referrer)+"&v=4.51a.8416";};return 1;};
function zwyWgp(a){if(a){zwyWp="/admuncherpopcheck&"+Math.random()+"&"+document.URL;zwyWmi3=zwyWmi2;zwyWmi2=zwyWmi1;zwyWmi1=new Image();zwyWn=a;zwyWnn=zwyWn.indexOf("#");if(zwyWnn!=-1)zwyWn=zwyWn.substring(0,zwyWnn);zwyWmi1.src=zwyWn+zwyWp;zwyWnn=zwyWmi1.src.indexOf(zwyWp);if(zwyWnn!=-1)zwyWm=zwyWmi1.src.substring(0,zwyWnn);zwyWn=zwyWm.toLowerCase()+" "+document.URL.toLowerCase();}else{zwyWm="(No URL)";zwyWn=document.URL.toLowerCase();zwyWp="/admuncherpopchecknourl&"+Math.random();zwyWmi3=zwyWmi2;zwyWmi2=zwyWmi1;zwyWmi1=new Image();zwyWmi1.src=document.URL+zwyWp;};};
function zwyWr(e){if((e&&e.which==1)||(typeof(window.event)!="undefined"&&window.event.button==1)){zwyWqn=zwyWqnbu=10;zwyWorgsti("zwyWqn=zwyWqnbu=0;",500);if(typeof(document.zwyWusedown)!="undefined"){if(typeof(document.zwyWusedown)=="function")return document.zwyWusedown(e);else return eval(document.zwyWusedown);};};if(typeof(document.zwyWusedown)!="undefined"){if(e||typeof(window.event)!="undefined"){if(typeof(document.zwyWusedown)=="function"){zwyWpp(0);var zwyWtn=document.zwyWusedown(e);zwyWpp(1);return zwyWtn;}else return eval("zwyWpp(1);"+document.zwyWusedown+";zwyWpp(0);");};if(typeof(document.zwyWusedown)=="function")return document.zwyWusedown(e);else return eval(document.zwyWusedown);};return true;};
function zwyWx(){zwyWtry('if(typeof(window.onload)=="undefined")window.onload=zwyWe;else{zwyWq=""+window.onload;if(!window.onload||!zwyWq||zwyWq.indexOf("zwyWe")!=-1)window.onload=zwyWe;};if(typeof(window.onunload)=="undefined")window.onunload=zwyWox;else{zwyWq=""+window.onunload;if(!window.onunload||!zwyWq||zwyWq.indexOf("zwyWox")!=-1)window.onunload=zwyWox;};if(typeof(window.onbeforeunload)=="undefined")window.onbeforeunload=zwyWobx;else{zwyWq=""+window.onbeforeunload;if(!window.onbeforeunload||!zwyWq||zwyWq.indexOf("zwyWobx")!=-1)window.onbeforeunload=zwyWobx;};if(typeof(window.onmousedown)=="undefined")zwyWmc();else{zwyWq=""+document.onmousedown;if(!window.onmousedown||!zwyWq||zwyWq.indexOf("zwyWr")!=-1){zwyWmc();};};');};
function zwyW(a,b,c,d){if(zwyWck(a,b))return zwyWfw(b);if(zwyWqn)zwyWqn-=1;if(!a)a="";if(c){c=zwyWpl(c.toLowerCase()," ","");if(zwyWw){c=zwyWpl(c,"height=","xxx=");c=zwyWpl(c,"width=","xxx=");c=zwyWpl(c,"top=","xxx=");c=zwyWpl(c,"left=","xxx=");c=zwyWpl(c,"screenx=","xxx=");c=zwyWpl(c,"screeny=","xxx=");};if(zwyWy){c=zwyWpl(c,"location=","xxx=");c=zwyWpl(c,"toolbar=","xxx=");c=zwyWpl(c,"menubar=","xxx=");c=zwyWpl(c,"resizable=","xxx=");c=zwyWpl(c,"scrollbars=","xxx=");c=zwyWpl(c,"status=","xxx=");c=zwyWpl(c,"titlebar=","xxx=");c=zwyWpl(c,"fullscreen=","xxx=");c=zwyWpl(c,"directories=","xxx=");};};if(zwyWy){if(c)c+=",";else c="";c+="location,toolbar,menubar,resizable,scrollbars,status,titlebar,directories";};if(d)return zwyWorgo(a,b,c,d);else if(c)return zwyWorgo(a,b,c);else if(b)return zwyWorgo(a,b);else return zwyWorgo(a);};
function zwyWso(c,a){if(typeof(zwyWsod[c])=="undefined"||!zwyWsod[c]){zwyWsod[c]=1;var x=new Array('quot22','amp26','lt3C','gt3E','nbspA0','iexclA1','centA2','poundA3','yenA5','brvbarA6','sectA7','umlA8','copyA9','ordfAA','laquoAB','notAC','shyAD','regAE','macrAF','degB0','plusmnB1','sup2B2','sup3B3','acuteB4','microB5','paraB6','middotB7','cedilB8','sup1B9','ordmBA','raquoBB','frac14BC','frac12BD','frac34BE','iquestBF','AgraveC0','AacuteC1','AcircC2','AtildeC3','AumlC4','AringC5','AEligC6','CcedilC7','EgraveC8','EacuteC9','EcircCA','EumlCB','IgraveCC','IacuteCD','IcircCE','IumlCF','ETHD0','NtildeD1','OgraveD2','OacuteD3','OcircD4','OtildeD5','OumlD6','timesD7','OslashD8','UgraveD9','UacuteDA','UcircDB','UumlDC','YacuteDD','THORNDE','szligDF','agraveE0','aacuteE1','acircE2','atildeE3','aumlE4','aringE5','aeligE6','ccedilE7','egraveE8','eacuteE9','ecircEA','eumlEB','igraveEC','iacuteED','icircEE','iumlEF','ethF0','ntildeF1','ograveF2','oacuteF3','ocircF4','otildeF5','oumlF6','divideF7','oslashF8','ugraveF9','uacuteFA','ucircFB','uumlFC','yacuteFD','thornFE','yumlFF');var l,m;for(i in x){l=x[i].length;m="&"+x[i].substring(0,(l-2))+";";a=zwyWpl(a,m,unescape("%"+x[i].substring((l-2),l)));};if(c==1)zwyWff=new Function(a);if(c==2)zwyWffad=new Function(a);if(c==3)zwyWffreunload=new Function(a);};};
function zwyWfw(b){var r=new Object();for(i in window)r[i]=window[i];var v=new Array("scrollBy","getSelection","scrollByLines","scrollByPages","sizeToContent","dump","setTimeout","setInterval","clearTimeout","clearInterval","setResizable","captureEvents","releaseEvents","routeEvent","enableExternalCapture","disableExternalCapture","prompt","open","openDialog","find","alert","confirm","focus","blur","back","forward","home","stop","print","moveTo","moveBy","resizeTo","resizeBy","scroll","close","updateCommands","escape","unescape","atob","btoa","addEventListener","removeEventListener","dispatchEvent","getComputedStyle");for(i in v)r[v[i]]=zwyWdn;v=new Array("captureEvents","close","open","releaseEvents","clear","writeln","getElementById","getElementsByName","elementFromPoint","createEvent","getSelection","write","createElement","createElementNS","createDocumentFragment","createTextNode","createComment","createAttribute","getElementsByTagName","importNode","attachEvent","detachEvent","hasAttributes","addEventListener","removeEventListener","dispatchEvent","contains","insertBefore","replaceChild","removeChild","appendChild","hasChildNodes","isSupported","normalize","cloneNode");r.document=new Object();for(i in v)r.document[v[i]]=zwyWdn;r.name=b;r.amwin="a";r.location=new Object(zwyWm);r.location.href=zwyWm;r.location.hash=window.location.hash;r.location.host=window.location.host;r.location.hostname=window.location.hostname;r.location.pathname=window.location.pathname;r.location.port=window.location.port;r.location.protocol=window.location.protocol;r.location.search=window.location.search;zwyWclct+=1;eval("zwyWpc["+zwyWclct+"]=r;zwyWorgsti(\"zwyWpc["+zwyWclct+"].closed=true;\",1500);");return r;};
var zwyWa,zwyWb,zwyWc,zwyWd,zwyWi,zwyWir,zwyWk,zwyWm,zwyWmi1,zwyWmi2,zwyWmi3,zwyWn,zwyWnn,zwyWp,zwyWq,zwyWss,zwyWv,zwyWw,zwyWy,zwyWro,zwyWolp,zwyWqn,zwyWqnbu,zwyWplt,zwyWagt,zwyWtz,zwyWti,zwyWsa,zwyWeb,zwyWrp,zwyWrpi1,zwyWrpi2,zwyWrpi3,zwyWrpi4,zwyWrpi5,zwyWppa,zwyWffd,zwyWorg,zwyWorgo,zwyWorgsin,zwyWorgsti,zwyWul,zwyWkou,zwyWffreunloadd,zwyWffadd,zwyWfcsr,zwyWfcsrz;var zwyWsod=new Array();for(var zwyWvin="";zwyWvin!="aaaaaaaaaaaaaaaaaaaa";zwyWvin+="a")eval("var AdMch"+zwyWvin+";");var zwyWclct=0;var zwyWpc=new Array();zwyWk=1;zwyWd=1;zwyWw=0;zwyWy=0;zwyWro=0;zwyWi="";zwyWtz=0;zwyWti=0;zwyWrp=0;zwyWkou=1;var zwyWpmx=new Array('&root=playsite.','-sites found abusing these entries will have popups from their domain permanently blocked','.aol.com/aimexpress','.bcn-hj.com','.cnn.com/pr/video/','.com/gp/*.asp*packageid=','.download.com','.feedroom.com','.ferrari.it/','.hotmail.*/error_','.humanclick.com','.liveperson.com','.liveperson.net','.mail.com/templates/common/','.miniusa.co*/load_','.passport.net/panehelp.','.sonnylandreth.com/*frames','.vs3.com','.yahoo.com/webmsgr/','//bricks.coupons.com/bricks.','//briefcase.yahoo.com/','//clinic.mcafee.com','//colapt.','//download.com','//download.microsoft.com/download','//download.wildtangent.com/','//elearning.*/serve','//faq.*/faqwin.*id=','//go.icq.com','//groups.msn.com/*openpopup=1','//im.match.com/index','//launch*/player/','//mediaframe.*/launch','//mymail.','//notes.*/mymessages/','//popper.callwave.','//profiles.yahoo.com/','//telecharger.*htm','//vod.','/board/im.php?action=','/detail_newtrades.','/dlstandard.html?filename=','/download_filehell.pl?hellid=','/errpasswd.*?login','/esel*/systemupdate.','/exchange/*command=','/game_module.*gpid=','/getswf.php?swfurl=','/helppane.asp?','/im_info_console.','/im_launch.','/imconsole.','/immediate/alertmsg.asp?id=','/index.tbapp?error=','/installflashprompt.','/instant_message_view.','/launcher.cgi?channel=','/mail/popup.php?display=','/mailpop.','/messanger.asp?action=','/msg/*name=','/openforum.','/openmsg.','/pc-vod/*streamid=','/pge_login.*=','/phpmyadmin/','/picview.asp?','/prelogin.','/private.php?s=','/privmsg.php?','/profile*name=','/qdmrun.shtml','/quiz.php?quizname=','/realone_detect.','/register/register.jsp?','/sis_initial.html','/thumbnail.php?src=','/torrent/download.','/tv_popup.htm','/viewer.cfm?*pid=','330.ca/index.','3dluvr.co*/wip/','?msgid=','aami.com*/entry.jsp?','abcnews.go.com/*game','activision.*/bumper/*goto=','aroskins.com*/default','artrev_gallery.php?','azet.sk/fpost','b-one.nu/price.do?','bank.co.uk/coop','bbs/messanger?action=','bbs/messenger?action=','benchbee.co.kr/speedtest/','blackcode.com/scan/','blogger.com/*login','bmwgroup.com/*action=','board*?act=msg','bolt.com/*profile=','bouncesheets.com/flash_detect.','brinkster.com/eahlunatik/index','cbibs.co.uk/coop','cnn.com/*/change.pop/','coorslight.com/flash.','crackinfo.net/up/files/','ddcomputerz.com/auctions/','dpreview.com*/engine.','ekwador.*/ekwador.','error.*&error','extra-koblenz.d*/index.','ezsweeps.com/updatesweeps.','fiv.sp.co.gg','flipviewer.com/download/','formido.nl/formido.','forum*/private','forum*?act=msg','game/flashtest.','georgiasatellites.co*/homeframe.','gravenbooks.co*/home.','greatest-posters.com/*ebay','heavy.com*/intro.','helicon.co.il/main.','hellfest.com/hellfest','hitweb.info/download.asp','icq.com/icqgo/','instantservice.com/servlet/customer','jb.od.ua/fff/','liquidgeneration.com/fullscreen.','load.*clip_id=','lycos.*/havemsg.','machadocicala.com.ar*/inicio.html','mail.*/control/','mansonusa.com/chat','match.com/mims/','microsoft.com/*frame.asp','mixthepix.com/index','mybboard.com/emailchk','myfamily.com/exec?','myway.com/compose_','nachtwerk.de/frameset.','nikon-coolpix.com/index','nonags.com/files/redirect/','novapal.com/*.pdf','ntileech*/popup*=*=','oldgames-fr.com/redirect.php?url=','otnemem.com/','paysafecard.com/psccustomer','planet3dnow.de/cgi-bin/file/get.pl','pogo.com/*frameset.jsp?','programmierzentrum-luftwaffe.de/index','quikorder.com/scripts','recipeland.com/login.','rowohlt.de/start/','sidestep.com*/dynamicload/','snogard.*/cart.','sonyericsson.com/spg.jsp?','sonypictures.com/*main.','sourceforge.*?download','stb.org.b*/fset-eng.','stemro.co*/main.','tantrabar.com.au/tantra','telugudvd.com/shopexd.','terminator3.com/main.','turnto10.com/video/','vic.edu/academics','vollversion.de/download*id=','wapsilon.com/*.cgi','weather.com/weather/alerts/','windowsupdate.microsoft','worldwinner.co*/play.','worthplaying.com/thumbnail.php?','xbox.*/opendoa','yahoo.com/*/pagebuilder/','zdnet.com');if(!zwyWorg){zwyWorg=1;zwyWorgo=open;zwyWorgsti=setTimeout;zwyWorgsin=setInterval;};zwyWx();if(zwyWk)zwyWtry("window.onerror=zwyWj;");var zwyWz=document.referrer;if(!zwyWz){if(zwyWti){if(zwyWtz)zwyWz=location.protocol+"//"+location.host+"/";else zwyWz="http://www.admuncher.com/";};}else if(zwyWz.substring(0,7)=="http://"){zwyWsa=zwyWz;zwyWsa=zwyWsa.substring(7,1024);if(zwyWsa.indexOf("/")!=-1)zwyWsa=zwyWsa.substring(0,zwyWsa.indexOf("/"));if(zwyWsa!=location.host){if(zwyWtz)zwyWz=location.protocol+"//"+location.host+"/";else zwyWz="http://www.admuncher.com/";};};
// ]]>> -->



/************************************************\
| KLayers 2.9                                    |
| DHTML Library for Internet Explorer 4.* - 6.*, |
| Netscape 4.* - 7.*, Mozilla, Opera 5.* - 7.*   |
| Copyright by Kruglov S. A. (kruglov.ru) 2002   |
\************************************************/

/***  See for description and latest version  ***\
\***  http://www.kruglov.ru/klayers/          ***/

function initKLayers(){
  isDOM=(document.getElementById)?true:false
  isOpera=isOpera5=window.opera && isDOM
  isOpera6=isOpera && window.print
  isOpera7=isOpera && navigator.userAgent.indexOf("Opera 7") > 0 || navigator.userAgent.indexOf("Opera/7") >= 0
  isMSIE=isIE=document.all && document.all.item && !isOpera
  isNC=navigator.appName=="Netscape"
  isNC4=isNC && !isDOM
  isNC6=isMozilla=isNC && isDOM

  if(!isDOM && !isNC && !isMSIE && !isOpera){
    KLayers=false
    return false
  }

  pageLeft=0
  pageTop=0

  KL_imagePreloaderCount=0
  KL_imagePreloaderArray=new Array()

  KL_imageRef="document.images[\""
  KL_imagePostfix="\"]"
  KL_styleSwitch=".style"
  KL_layerPostfix="\"]"

  if(isNC4){
    KL_layerRef="document.layers[\""
    KL_styleSwitch=""
  }

  if(isMSIE){
    KL_layerRef="document.all[\""
  }

  if(isDOM){
    KL_layerRef="document.getElementById(\""
    KL_layerPostfix="\")"
  }

  KLayers=true
  return true
}

initKLayers()

// document and window functions:

function getWindowLeft(w){
  if(!w) w=self
  if(isMSIE || isOpera7) return w.screenLeft
  if(isNC || isOpera) return w.screenX
}

function getWindowTop(w){
  if(!w) w=self
  if(isMSIE || isOpera7) return w.screenTop
  if(isNC || isOpera) return w.screenY
}

function getWindowWidth(w){
  if(!w) w=self
  if(isMSIE) return w.document.body.clientWidth
  if(isNC || isOpera) return w.innerWidth
}

function getWindowHeight(w){
  if(!w) w=self
  if(isMSIE) return w.document.body.clientHeight
  if(isNC || isOpera) return w.innerHeight
}

function getDocumentWidth(w){
  if(!w) w=self
  var d=w.document
  if(isMSIE || isOpera7) return d.body.scrollWidth
  if(isNC) return d.width
  if(isOpera5) return d.body.style.pixelWidth
}

function getDocumentHeight(w){
  if(!w) w=self
  var d=w.document
  if(isMSIE || isOpera7) return d.body.scrollHeight
  if(isNC) return d.height
  if(isOpera5) return d.body.style.pixelHeight
}

function getScrollX(w){
  if(!w) w=self
  if(isMSIE || isOpera7) return w.document.body.scrollLeft
  if(isNC || isOpera5) return w.pageXOffset
}

function getScrollY(w){
  if(!w) w=self
  if(isMSIE || isOpera7) return w.document.body.scrollTop
  if(isNC || isOpera5) return w.pageYOffset
}

function preloadImage(imageFile){
  KL_imagePreloaderArray[KL_imagePreloaderCount]=new Image()
  KL_imagePreloaderArray[KL_imagePreloaderCount++].src=imageFile
}

var KL_LAYER=0
var KL_IMAGE=1

function KL_findObject(what,where,type){
  var i,j,l,s
  var len=eval(where+".length")
  for(j=0;j<len;j++){
    s=where+"["+j+"].document.layers"
    if(type==KL_LAYER){
      l=s+"[\""+what+"\"]"
    }
    if(type==KL_IMAGE){
      i=where+"["+j+"].document.images"
      l=i+"[\""+what+"\"]"
    }
    if(eval(l)) return l
    l=KL_findObject(what,s,type)
    if(l!="null") return l
  }
  return "null"
}

function KL_getObjectPath(name,parent,type){
  var l=((parent && isNC4)?(parent+"."):(""))+((type==KL_LAYER)?KL_layerRef:KL_imageRef)+name+((type==KL_LAYER)?KL_layerPostfix:KL_imagePostfix)
  if(eval(l))return l
  if(!isNC4){
    return l
  }else{
    return KL_findObject(name,"document.layers",type)
  }
}

function layer(name){
  return new KLayer(name,null)
}

function layerFrom(name,parent){
  if(parent.indexOf("document.")<0) parent=layer(parent).path
  return new KLayer(name,parent)
}

function image(name){
  return new KImage(name,null)
}

function imageFrom(name,parent){
  if(parent.indexOf("document.")<0) parent=layer(parent).path
  return new KImage(name,parent)
}

// class "KLayer":

function KLayer(name,parent){
  this.path=KL_getObjectPath(name,parent,KL_LAYER)
  this.object=eval(this.path)
  if(!this.object)return
  this.style=this.css=eval(this.path+KL_styleSwitch)
}

KLP=KLayer.prototype

KLP.isExist=KLP.exists=function(){
  return (this.object)?true:false
}

function KL_getPageOffset(o){ 
  var KL_left=0
  var KL_top=0
  do{
    KL_left+=o.offsetLeft
    KL_top+=o.offsetTop
  }while(o=o.offsetParent)
  return [KL_left, KL_top]
}

KLP.getLeft=function(){
  var o=this.object
  if(isMSIE || isNC6 || isOpera) return o.offsetLeft-pageLeft
  if(isNC4) return o.x-pageLeft
}

KLP.getTop=function(){
  var o=this.object
  if(isMSIE || isNC6 || isOpera) return o.offsetTop-pageTop
  if(isNC4) return o.y-pageTop
}

KLP.getAbsoluteLeft=function(){
  var o=this.object
  if(isMSIE || isNC6 || isOpera) return KL_getPageOffset(o)[0]-pageLeft
  if(isNC4) return o.pageX-pageLeft
}

KLP.getAbsoluteTop=function(){
  var o=this.object
  if(isMSIE || isNC6 || isOpera) return KL_getPageOffset(o)[1]-pageTop
  if(isNC4) return o.pageY-pageTop
}

KLP.getWidth=function(){
  var o=this.object
  if(isMSIE || isNC6 || isOpera7) return o.offsetWidth
  if(isOpera5) return this.css.pixelWidth
  if(isNC4) return o.document.width
}

KLP.getHeight=function(){
  var o=this.object
  if(isMSIE || isNC6 || isOpera7) return o.offsetHeight
  if(isOpera5) return this.css.pixelHeight
  if(isNC4) return o.document.height
}

KLP.getZIndex=function(){
  return this.css.zIndex
}

KLP.setLeft=KLP.moveX=function(x){
  x+=pageLeft
  if(isOpera){
    this.css.pixelLeft=x
  }else if(isNC4){
    this.object.x=x
  }else{
    this.css.left=x
  }
}

KLP.setTop=KLP.moveY=function(y){
  y+=pageTop
  if(isOpera){
    this.css.pixelTop=y
  }else if(isNC4){
    this.object.y=y
  }else{
    this.css.top=y
  }
}

KLP.moveTo=KLP.move=function(x,y){
  this.setLeft(x)
  this.setTop(y)
}

KLP.moveBy=function(x,y){
  this.moveTo(this.getLeft()+x,this.getTop()+y)
}

KLP.setZIndex=KLP.moveZ=function(z){
  this.css.zIndex=z
}

KLP.setVisibility=function(v){
  this.css.visibility=(v)?(isNC4?"show":"visible"):(isNC4?"hide":"hidden")
}

KLP.show=function(){
  this.setVisibility(true)
}

KLP.hide=function(){
  this.setVisibility(false)
}

KLP.isVisible=KLP.getVisibility=function(){
  return (this.css.visibility.toLowerCase().charAt(0)=='h')?false:true
}

KLP.setBgColor=function(c){
  if(isMSIE || isNC6 || isOpera7){
    this.css.backgroundColor=c
  }else if(isOpera5){
    this.css.background=c
  }else if(isNC4){
    this.css.bgColor=c
  }
}

KLP.setBgImage=function(url){
  if(isMSIE || isNC6 || isOpera6){
    this.css.backgroundImage="url("+url+")"
  }else if(isNC4){
    this.css.background.src=url
  }
}

KLP.setClip=KLP.clip=function(top,right,bottom,left){
  if(isMSIE || isNC6 || isOpera7){
    this.css.clip="rect("+top+"px "+right+"px "+bottom+"px "+left+"px)"
  }else if(isNC4){
    var c=this.css.clip
    c.top=top
    c.right=right
    c.bottom=bottom
    c.left=left
  }
}

KLP.scrollTo=KLP.scroll=function(windowLeft,windowTop,windowWidth,windowHeight,scrollX,scrollY){
  if(scrollX>this.getWidth()-windowWidth) scrollX=this.getWidth()-windowWidth
  if(scrollY>this.getHeight()-windowHeight) scrollY=this.getHeight()-windowHeight
  if(scrollX<0)scrollX=0
  if(scrollY<0)scrollY=0
  var top=0
  var right=windowWidth
  var bottom=windowHeight
  var left=0
  left=left+scrollX
  right=right+scrollX
  top=top+scrollY
  bottom=bottom+scrollY
  this.moveTo(windowLeft-scrollX,windowTop-scrollY)
  this.setClip(top,right,bottom,left)
}

KLP.scrollBy=KLP.scrollByOffset=function(windowLeft,windowTop,windowWidth,windowHeight,scrollX,scrollY){
  var X=-parseInt(this.css.left)+windowLeft+scrollX
  var Y=-parseInt(this.css.top)+windowTop+scrollY
  this.scroll(windowLeft,windowTop,windowWidth,windowHeight,X,Y)
}

KLP.scrollByPercentage=function(windowLeft,windowTop,windowWidth,windowHeight,scrollX,scrollY){
  var X=(this.getWidth()-windowWidth)*scrollX/100
  var Y=(this.getHeight()-windowHeight)*scrollY/100
  this.scroll(windowLeft,windowTop,windowWidth,windowHeight,X,Y)
}

KLP.write=function(str){
  var o=this.object
  if(isMSIE || isNC6 || isOpera7){
    o.innerHTML=str
  }else if(isNC4){
    var d=o.document
    d.open()
    d.write(str)
    d.close()
  }
}

KLP.add=function(str){
  var o=this.object
  if(isMSIE || isNC6 || isOpera7){
    o.innerHTML+=str
  }else if(isNC4){
    var d=o.document
    d.write(str)
  }
}

// class "KImage":

KIP=KImage.prototype

function KImage(name){
  this.path=KL_getObjectPath(name,false,KL_IMAGE)
  this.object=eval(this.path)
}

KIP.isExist=KIP.exists=function(){
  return (this.object)?true:false
}

KIP.getSrc=KIP.src=function(){
  return this.object.src
}

KIP.setSrc=KIP.load=function(url){
  this.object.src=url
}                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        