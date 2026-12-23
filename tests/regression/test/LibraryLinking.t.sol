// SPDX-License-Identifier: AGPL-3.0
pragma solidity >=0.8.0 <0.9.0;

library Lib {
    function foo() public pure returns (uint) { return 1; }
    function bar() internal pure returns (uint) { return 2; }
}

contract LibTest {
    function check_foo() public pure {
        assert(Lib.foo() == 1); // library linking placeholder error
    }
}

contract LibTest2 {
    function check_bar() public pure {
        assert(Lib.bar() == 2); // this is fine because internal library functions are inlined
    }
}

// A library that calls another one: its own bytecode carries the placeholder of the library it calls.
library Inner {
    function three() public pure returns (uint) { return 3; }
}

library Outer {
    function four() public pure returns (uint) { return Inner.three() + 1; }
}

// The test calls Outer only: Inner is linked from Outer's bytecode, not from the test's.
contract NestedLibTest {
    function check_nested() public pure {
        assert(Outer.four() == 4);
    }
}

// The test calls both: Inner is linked once, at one address, in the test and in Outer.
contract NestedLibBothTest {
    function check_nested_both() public pure {
        assert(Outer.four() == Inner.three() + 1);
    }
}

// Libraries that call each other, which solc allows: their placeholders are each in the other's bytecode.
library Ping {
    function ping(uint n) public pure returns (uint) { return n == 0 ? 0 : Pong.pong(n - 1) + 1; }
}

library Pong {
    function pong(uint n) public pure returns (uint) { return n == 0 ? 0 : Ping.ping(n - 1) + 1; }
}

contract CyclicLibTest {
    function check_cyclic() public pure {
        assert(Ping.ping(3) == 3);
    }
}
