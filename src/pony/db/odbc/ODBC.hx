package pony.db.odbc;

#if nodejs
import pony.db.ISQL;
import pony.db.Table;

/**
 * ODBC
 * @author AxGord <axgord@gmail.com>
 */
class CODBC extends pony.db.odbc.nodejs.ODBC implements ISQL {

	private var tables: Map<String, Table> = [];

	/**
	 * Select table
	 */
	public function resolve(table: String): Table {
		var t: Table = tables[table];
		if (t == null) {
			t = new Table(this, escapeId(table));
			tables[table] = t;
		}
		return t;
	}

	/**
	 * Close connection and destroy object
	 */
	override public function destroy(): Void {
		tables = null;
		connected = null;
		super.destroy();
	}

}

/**
 * ODBC
 * @author AxGord <axgord@gmail.com>
 */
@:forward abstract ODBC(CODBC) {

	public function new(connectionString: String): Void {
		this = new CODBC(connectionString);
	}

	@:op(a.b) public inline function resolve(s: String): Table {
		return this.resolve(s);
	}

}
#end
