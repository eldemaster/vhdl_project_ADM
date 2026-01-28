library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all;

--! @file integrator_block.vhd
--! @brief Single integrator (accumulator) stage.
--! @details Output accumulates input when enabled.
--! @param Nbit Input width in bits.
--! @param Mbit Accumulator/output width in bits.
--! @param clk System clock.
--! @param enabler Enable for accumulation.
--! @param reset Synchronous reset.
--! @param input Current sample.
--! @param output Accumulated output.
entity integrator_block is

	generic(Nbit : integer; Mbit : integer);
	port (
		clk     : in   std_logic;  -- System clock
		enabler : in   std_logic;  -- Enable for accumulation
		reset   : in   std_logic;  -- Synchronous reset
		input   : in   std_logic_vector(Nbit-1 downto 0); -- Current input
		output	: out  std_logic_vector(Mbit-1 downto 0) -- Accumulated output
	);

end integrator_block;


architecture integrator_arch1 of integrator_block is

	component flipflop
		generic(Nbit : integer := 4);
		port (
			clk         : in  std_logic;
			enabler     : in  std_logic;
			reset       : in  std_logic;
			inputData   : in  std_logic_vector(Nbit-1 downto 0);
			outputData  : out std_logic_vector(Nbit-1 downto 0)
		);
	end component flipflop;

	signal savedData : std_logic_vector(Mbit-1 downto 0); -- accumulator register
	signal outputRW  : std_logic_vector(Mbit-1 downto 0); -- next value

begin

	-- Combinational sum of input and previous accumulator state.
	outputRW <= std_logic_vector( resize(signed(input),Mbit) + resize(signed(savedData),Mbit) );
	output <= outputRW;
	flipflopComponent: flipflop generic map (Nbit => Mbit) port map (clk => clk, enabler => enabler, reset => reset, inputData => outputRW, outputData => savedData);

end integrator_arch1;
