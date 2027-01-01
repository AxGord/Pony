package pony.net.http.modules.mlang;

import pony.text.tpl.ITplPut;

/**
 * MLangConnect
 * @author AxGord <axgord@gmail.com>
 */
final class MLangConnect extends ModuleConnect<MLang> {

	public inline function translate(from: String, text: String): String return base.langTable.translate(from, cpq.lang, text);

	#if (haxe_ver < 4.2) override #end
	public function tpl(parent: ITplPut): ITplPut return new MLangPut(this, null, parent);

}
