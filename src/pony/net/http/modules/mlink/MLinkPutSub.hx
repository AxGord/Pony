package pony.net.http.modules.mlink;

import pony.text.tpl.ITplPut;
import pony.text.tpl.TplData;
import pony.text.tpl.Valuator;

/**
 * MLinkPutSub
 * @author AxGord <axgord@gmail.com>
 */
@:build(com.dongxiguo.continuation.Continuation.cpsByMeta(':async'))
final class MLinkPutSub extends Valuator<MLinkPut, String> {

	@:async override public function valuBool(name: String): Bool {
		return name == 'selected' ? a.a.cpq.page == b || a.a.cpq.page == '$b/' : null;
	}

	@:async override public function tag(name: String, content: TplData, arg: String, args: Map<String, String>, ?kid: ITplPut): String {
		if (name == 'selected') return @await super.tag(name, content, arg, args, kid);
		final r = @await valu(name, arg);
		return r != null ? @await super.tag(name, content, arg, args, kid) : @await parentTag(name, content, arg, args, kid);
	}

	@:async override public function valu(name: String, arg: String): String {
		return switch name {
			case 'v': '/$b';
			case _: null;
		}
	}

}
