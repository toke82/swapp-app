// SPDX-License-Identifier: MIT
// For testing in Arbitrum forked: forge test -vvvv --fork-url https://arb1.arbitrum.io/rpc --match-test

pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../src/SwapApp.sol";

contract SwapAppTest is Test {

    SwapApp app;
    address uniswapV2SwappRouterAddress = 0x4752ba5DBc23f44D87826276BF6Fd6b1C372aD24;
    address user = 0x; // Address with USDT in Arbitrum Mainnet
    address USDT = 0xFd086bC7CD5C481DCC9C85ebE478A1C0b69FCbb9; // USDT address in Arbiturm Mainnet
    address DAI = 0xDA10009cBd5D07dd0CeCc66161FC93D7c9000da1; // DAI address in Arbitrum Mainet

    function setUp() public {
        app = new SwapApp(uniswapV2SwappRouterAddress);
    }

    function testHasBeenDeployedCorrectly() public view {
        assert(app.V2Router02Address() == uniswapV2SwappRouterAddress);
    }

    function testSwapTokensCorrectly() public {
        vm.startPrank(user);
        uint256 amountIn = 5 * 1e6;
        uint256 amountOutMin = 4 * 1e18;
        IERC20(USDT).approve(address(app), amountIn);
        uint256 deadline = 1768491425 + 1000000000;
        address [] memory path = new address[](2);
        path[0] = USDT;
        path[1] = DAI;

        uint256 usdtbalanceBefore = IERC20(USDT).balanceOf(user);
        uint256 daibalanceBefore = IERC20(DAI).balanceOf(user);
        app.swapTokens(amountIn, amountOutMin, path, deadline);
        uint256 usdtbalanceAfter = IERC20(USDT).balanceOf(user);
        uint256 daibalanceAfter = IERC20(DAI).balanceOf(user);

        assert(usdtbalanceAfter == usdtbalanceBefore - amountIn);
        assert(daibalanceAfter > daibalanceBefore);

        vm.stopPrank();
    }

}