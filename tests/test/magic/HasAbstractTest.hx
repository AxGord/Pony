package magic;

import massive.munit.Assert;
import pony.magic.HasAbstract;

#if (haxe_ver >= 4.2) abstract #end
class MyAbstractBaseClass implements HasAbstract {

	public function new() {}

	public inline function common(): String {
		return 'bar';
	}

	@:abstract public function intToString(i: Int): String;

}

private class ChildClass extends MyAbstractBaseClass {

	public function new() {
		super();
	}

	#if (haxe_ver < 4.2) override #end
	public function intToString(i: Int): String {
		return 'foo';
	}

}

class HasAbstractTest {

	@Test public function test(): Void {
		final x: ChildClass = new ChildClass();
		Assert.areEqual(x.intToString(12), 'foo');
		Assert.areEqual(x.common(), 'bar');
	}

}
