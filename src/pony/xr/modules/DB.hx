package pony.xr.modules;

import haxe.xml.Fast;
import pony.db.Table;
import pony.db.mysql.MySQL;

/**
 * @author AxGord <axgord@gmail.com>
 */
class DB implements IXRModule implements ICanBeCopied<DB> {

	public var source: MySQL;
	public var table: Table;

	public function new(source: MySQL) {
		this.source = source;
	}

	public inline function setTable(name: String): Void table = source.resolve(name);
	public inline function copy(): DB return new DB(source);

	public function run(xr: XmlRequest, x: Fast, result: Dynamic -> Void): Void {
		var n: String = x.has.n ? x.att.n : 'default';
		var table: Table = x.has.table ? source.resolve(x.att.table) : table;
		var mode: String = x.has.mode ? x.att.mode : 'stream';
		// todo
	}

}
