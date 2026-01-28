library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

--! @file integrator_stages.vhd
--! @brief 5-stage integrator chain for CIC filter.
--! @details
--!  - Each stage performs y[n] = y[n-1] + x[n].
--!  - Bit growth is +1 per stage, total +5 bits at output.
--! @param Nbit Input width (original, before comb growth).
--! @param clk System clock.
--! @param enabler Enable for integration.
--! @param reset Synchronous reset.
--! @param input Input sample (+5 bits).
--! @param output Output sample (+10 bits).
entity integrator_stages is

	generic(Nbit : integer);
	port (
		clk     : in   std_logic;  -- System clock
		enabler : in   std_logic;  -- Enable for integration
		reset   : in   std_logic;  -- Synchronous reset
		input   : in   std_logic_vector(Nbit+5-1 downto 0);  -- Input (+5 bits)
		output	: out  std_logic_vector(Nbit+10-1 downto 0)  -- Output (+10 bits)
	);

end integrator_stages;

architecture integrator_stages_arch1 of integrator_stages is

	component integrator_block is
		generic(Nbit : integer; Mbit : integer);
		port (
			clk     : in   std_logic;
			enabler : in   std_logic;
			reset   : in   std_logic;
			input   : in   std_logic_vector(Nbit-1 downto 0);
			output	: out  std_logic_vector(Mbit-1 downto 0)
		);
	end component integrator_block;

	signal inside0 : std_logic_vector (Nbit+6-1 downto 0);
	signal inside1 : std_logic_vector (Nbit+7-1 downto 0);
	signal inside2 : std_logic_vector (Nbit+8-1 downto 0);
	signal inside3 : std_logic_vector (Nbit+9-1 downto 0);

begin

	integratorBlockComponent0: integrator_block generic map(Nbit => Nbit+5, Mbit => Nbit+6) port map (clk, enabler, reset, input, inside0);
	integratorBlockComponent1: integrator_block generic map(Nbit => Nbit+6, Mbit => Nbit+7) port map (clk, enabler, reset, inside0, inside1);
	integratorBlockComponent2: integrator_block generic map(Nbit => Nbit+7, Mbit => Nbit+8) port map (clk, enabler, reset, inside1, inside2);
	integratorBlockComponent3: integrator_block generic map(Nbit => Nbit+8, Mbit => Nbit+9) port map (clk, enabler, reset, inside2, inside3);
	integratorBlockComponent4: integrator_block generic map(Nbit => Nbit+9, Mbit => Nbit+10) port map (clk, enabler, reset, inside3, output);

end integrator_stages_arch1;
