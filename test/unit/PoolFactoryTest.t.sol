// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import { Test, console } from "forge-std/Test.sol";
import { PoolFactory } from "../../src/PoolFactory.sol";
import { ERC20Mock } from "@openzeppelin/contracts/mocks/token/ERC20Mock.sol";

// Contrato de teste para a PoolFactory
contract PoolFactoryTest is Test {
    PoolFactory factory;
    ERC20Mock mockWeth;
    ERC20Mock tokenA;
    ERC20Mock tokenB;

    // Configuração inicial dos testes
    function setUp() public {
        mockWeth = new ERC20Mock();
        factory = new PoolFactory(address(mockWeth));
        tokenA = new ERC20Mock();
        tokenB = new ERC20Mock();
    }

    // Testa a criação de um novo pool
    function testCreatePool() public {
        address poolAddress = factory.createPool(address(tokenA));
        assertEq(poolAddress, factory.getPool(address(tokenA)));
        assertEq(address(tokenA), factory.getToken(poolAddress));
    }

    // Testa que não é possível criar um pool que já existe
    function testCantCreatePoolIfExists() public {
        factory.createPool(address(tokenA));
        vm.expectRevert(abi.encodeWithSelector(PoolFactory.PoolFactory__PoolAlreadyExists.selector, address(tokenA)));
        factory.createPool(address(tokenA));
    }
}