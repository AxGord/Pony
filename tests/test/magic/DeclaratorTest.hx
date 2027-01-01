package magic;

import magic.DeclaratorTest.DeclaratorTestHelper;
import massive.munit.Assert;
import pony.magic.Declarator;

class DeclaratorTestHelper implements Declarator {

	public static var a: String = 'hello';
	public static var b: String;

	public static inline function __init__(): Void b = a;

	@:arg private var i: Int;
	@:arg private var j: Int = 3;

	public function sum(): Int return i + j;

}

class DeclaratorTestHelperSub extends DeclaratorTestHelper {

	@:arg private var v: Int;

	public function new(i: Int, j: Int = 2) {
		super(i, j);
	}

	override public function sum(): Int {
		return super.sum() * v;
	}

}

class DeclaratorTest {

	@Test public function staticInit(): Void {
		Assert.areEqual(DeclaratorTestHelper.b, DeclaratorTestHelper.a);
		Assert.areEqual(DeclaratorTestHelper.b, 'hello');
	}

	@Test public function const(): Void {
		final d: DeclaratorTestHelper = new DeclaratorTestHelper(5, 6);
		Assert.areEqual(d.sum(), 11);

		final declaratorTestHelper: DeclaratorTestHelper = new DeclaratorTestHelper(5);
		Assert.areEqual(declaratorTestHelper.sum(), 8);
	}

	@Test public function subEmpty(): Void {
		final d: DeclaratorTestHelperSub = new DeclaratorTestHelperSub(3, 5, 6);
		Assert.areEqual(d.sum(), 33);

		final declaratorTestHelperSub: DeclaratorTestHelperSub = new DeclaratorTestHelperSub(2, 5);
		Assert.areEqual(declaratorTestHelperSub.sum(), 14);
	}

}
