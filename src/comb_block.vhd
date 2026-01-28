library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

--! @file comb_block.vhd
--! @brief Single comb stage (differentiator with 1-sample delay).
--! @details Output = input - delayed(input) when enabled.
--! @param Nbit Input width in bits.
--! @param clk System clock.
--! @param comb_enabler Enable for delay update.
--! @param reset Synchronous reset.
--! @param input Current sample.
--! @param output Difference output (+1 bit).
entity comb_block is

	generic(Nbit : integer);
	port (
		clk          : in   std_logic;  -- System clock
		comb_enabler : in   std_logic;  -- Enable for delay register
		reset        : in   std_logic;  -- Synchronous reset
		input        : in   std_logic_vector(Nbit-1 downto 0);  -- Current sample
		output       : out  std_logic_vector(Nbit downto 0)     -- Difference (+1 bit)
	);

end comb_block;


architecture comb_block_arch1 of comb_block is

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

	signal storedData  : std_logic_vector(Nbit-1 downto 0); -- 1-sample delay

begin


	-- GEN: generate
	fpfp:  flipflop generic map(Nbit => Nbit) port map (clk, comb_enabler, reset, input, storedData);
	-- end generate GEN

	-- Combinational difference, sized to Nbit+1.
	output <= std_logic_vector( resize(signed(input),Nbit+1) - resize(signed(storedData),Nbit+1) );


end comb_block_arch1;
