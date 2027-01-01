package pony.net.http.modules.mfb;

import pony.fs.Dir;
import pony.net.http.WebServer.EConnect;
import pony.net.http.sn.FB;
import pony.text.TextTools;
import pony.text.tpl.ITplPut;
import pony.text.tpl.Tpl;
import pony.text.tpl.TplPut;

@:build(com.dongxiguo.continuation.Continuation.cpsByMeta(':async'))
final class MFBPrePut extends TplPut<String, {}> {

	@:async override public function shortTag(name: String, arg: String, ?kid: ITplPut): String {
		switch name {
			case 'appid': return a;
			case _: return @await super.shortTag(name, arg, kid);
		}
	}

}

/**
 * MFB
 * @author AxGord
 */
final class MFB implements IModule {

	public var fb: FB;
	public var appid: String;
	public var server: WebServer;
	public var buttonData: String;

	public function new(appid: String, secret: String = '', phpsdk: String = 'facebook-php-sdk-v4/autoload.php') {
		fb = #if php new FB(appid, secret, phpsdk) #else new FB(appid, secret) #end;
		this.appid = appid;
		final s: String = TextTools.includeFileFromCurrentDir('mfb.tpl');
		new Tpl(MFBPrePut, appid, s).gen(null, null, function(r) buttonData = r);
	}

	public function init(dir: Dir, server: WebServer): Void {
		this.server = server;
	}

	public function connect(cpq: CPQ): EConnect {
		if (!cpq.connection.params.exists('fbauth')) return REG(cast new MFBConnect(this, cpq));
		cpq.connection.sessionStorage['fb_token'] = cpq.connection.params['fbauth'];
		cpq.connection.params.remove('fbauth');
		cpq.connection.endAction();
		return BREAK;
	}

}
