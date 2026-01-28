library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

--! @file comb_stages.vhd
--! @brief 5-stage comb (differentiator) chain for CIC filter.
--! @details
--!  - Each stage computes y[n] = x[n] - x[n-1].
--!  - Bit growth is +1 per stage, total +5 bits at output.
--! @param Nbit Input width in bits.
--! @param clk System clock.
--! @param comb_enabler Enable for comb update.
--! @param reset Synchronous reset.
--! @param input Input sample.
--! @param output Output sample (+5 bits).
entity comb_stages is

	generic(Nbit : integer);
	port (
		clk          : in   std_logic;  -- System clock
		comb_enabler : in   std_logic;  -- Enable for comb update
		reset        : in   std_logic;  -- Synchronous reset
		input        : in   std_logic_vector(Nbit-1 downto 0);  -- Input sample
		output       : out  std_logic_vector(Nbit + 5 -1 downto 0) -- Output (+5 bits)
	);

end comb_stages;

architecture comb_stages_arch1 of comb_stages is

	component comb_block is
		generic(Nbit : integer);
		port (
			clk          : in   std_logic;
			comb_enabler : in   std_logic;
			reset        : in   std_logic;
			input        : in   std_logic_vector(Nbit-1 downto 0);
			output       : out  std_logic_vector(Nbit downto 0)
		);
	end component comb_block;

	signal inside0 : std_logic_vector (Nbit downto 0);
	signal inside1 : std_logic_vector (Nbit+1 downto 0);
	signal inside2 : std_logic_vector (Nbit+2 downto 0);
	signal inside3 : std_logic_vector (Nbit+3 downto 0);
	signal inside4 : std_logic_vector (Nbit+4 downto 0);

begin

	c_b0: comb_block generic map(Nbit => Nbit)   port map (clk, comb_enabler, reset, input, inside0);
	c_b1: comb_block generic map(Nbit => Nbit+1) port map (clk, comb_enabler, reset, inside0, inside1);
	c_b2: comb_block generic map(Nbit => Nbit+2) port map (clk, comb_enabler, reset, inside1, inside2);
	c_b3: comb_block generic map(Nbit => Nbit+3) port map (clk, comb_enabler, reset, inside2, inside3);
	c_b4: comb_block generic map(Nbit => Nbit+4) port map (clk, comb_enabler, reset, inside3, inside4);
	output <= inside4;

end comb_stages_arch1;
