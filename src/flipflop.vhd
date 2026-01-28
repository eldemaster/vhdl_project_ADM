library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all;


--! @file flipflop.vhd
--! @brief Generic register with enable and synchronous reset.
--! @param Nbit Width in bits.
--! @param clk System clock.
--! @param enabler Load enable.
--! @param reset Synchronous reset.
--! @param inputData D input.
--! @param outputData Q output.
entity flipflop is

	generic(Nbit : integer := 4);
	port (
		clk         : in  std_logic;  -- System clock
		enabler     : in  std_logic;  -- Load enable
		reset       : in  std_logic;  -- Synchronous reset
		inputData   : in  std_logic_vector(Nbit-1 downto 0); -- D input
		outputData  : out std_logic_vector(Nbit-1 downto 0)  -- Q output
	);

end flipflop;

architecture arch of flipflop is

begin

	registerProcess: process(clk,reset,inputData) begin
		if (clk'event and clk = '1') then
			if (reset = '1') then
				outputData <= (others => '0');
			else
				if (enabler = '1') then
					outputData <= inputData;
				end if;
			end if;
		end if;
	end process registerProcess;

end arch;
