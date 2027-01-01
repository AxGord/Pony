package pony.text.tpl;

using StringTools;

/**
 * Valuator
 * @author AxGord
 */
@:build(com.dongxiguo.continuation.Continuation.cpsByMeta(':async'))
class Valuator<C1, C2> extends TplPut<C1, C2> {

	public function new(data: C1, datad: C2, ?parent: ITplPut) {
		super(data, datad, parent);
	}

	@:async override public function tag(name: String, content: TplData, arg: String, args: Map<String, String>, ?kid: ITplPut): String {
		final b: Null<Bool> = @await valuBool(name);
		if (b != null) return if (args.exists('!'))
			b ? '' : @await tplData(content)
		else if (b)
			@await tplData(content)
		else
			'';
		var v: String = @await valu(name, arg);
		if (v == null) return @await super.tag(name, content, arg, args, kid);
		if (args.exists('htmlEscape')) v = v.htmlEscape();
		if (v == '') return args.exists('!') ? @await tplData(content) : '';
		if (args.exists('!')) return '';
		return @await sub(v, null, ValuePut, content);
	}

	@:async override public function shortTag(name: String, arg: String, ?kid: ITplPut): String {
		final v: String = @await valu(name, arg);
		return v != null ? v : @await super.shortTag(name, arg, kid);
	}

	@:async public function valu(name: String, arg: String): String {
		return null;
	}

	@:async public function valuBool(name: String): Null<Bool> {
		return null;
	}

}
