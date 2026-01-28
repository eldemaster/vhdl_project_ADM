library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all;


--! @file zeroInsertionSampler.vhd
--! @brief Zero-insertion block for interpolation.
--! @details Passes input when enabled, otherwise outputs zeros.
--! @param Nbit Data width in bits.
--! @param enabler Pass-through enable.
--! @param inputData Input sample.
--! @param outputData Output sample or zero.
entity zeroInsertionSampler is

	generic(Nbit : integer);
	port (
		enabler     : in  std_logic;  -- When '1', pass input
		inputData   : in  std_logic_vector(Nbit-1 downto 0); -- Input sample
		outputData  : out std_logic_vector(Nbit-1 downto 0)  -- Zero-inserted output
	);

end zeroInsertionSampler;

architecture arch of zeroInsertionSampler is

begin

	outputData <= inputData when enabler = '1' else (others => '0');

end arch;
