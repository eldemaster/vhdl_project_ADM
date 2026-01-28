-------------------------------------------------
--! Project : SPI CIC
--! <br>
--! Author : Emiliano Sisinni / Modified for CIC
--! <br>
--! Date : AY2023/2024
--! <br>
--! Company : UniBS
--! <br>
--! File : top_spicic.vhd
--! <br>
--! Brief : Top-level wrapper for SPI + CIC filter chain on DE10-Nano.
-------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

--! @file top_spicic.vhd
--! @brief Board-level top entity.
--! @details Connects the SPI interface on Arduino header to the CIC filter chain.
--! @param FPGA_CLK1_50 50 MHz system clock.
--! @param SW On-board switches (unused).
--! @param KEY Pushbuttons (KEY(0) used by basic_spi).
--! @param LED Status LEDs.
--! @param ARDUINO_IO Arduino header pins.
entity top_spicic is
	port(
		FPGA_CLK1_50: in std_logic; -- 50 MHz system clock
		SW: in std_logic_vector(3 downto 0); -- Unused switches
		KEY: in std_logic_vector(2 downto 0); -- Pushbuttons (KEY(0) used)
		LED: out std_logic_vector(1 downto 0); -- Status LEDs
		ARDUINO_IO: inout std_logic_vector(15 downto 0) -- Arduino header
	);
end top_spicic;

architecture top_arch of top_spicic is
begin

	-- SPI + CIC core
	spi0:entity work.basic_spi 
	generic map(
			DATA_W 	=> 16,			-- FIFO and SPI data width in bits
			Nbit 	=> 4 					-- log2(data width)
			)
	port map(
		OSC_FPGA => FPGA_CLK1_50,
		PB => KEY(1 downto 0),
		SYS_SPI_MOSI => ARDUINO_IO(11),
		SYS_SPI_MISO => ARDUINO_IO(12),
		SYS_SPI_SCK => ARDUINO_IO(13),
		LED => LED(1 downto 0)
		);

	-- Simple probe routing to spare header pins (optional debug)
	ARDUINO_IO(7) <= ARDUINO_IO(11); -- MOSI mirror
	ARDUINO_IO(6) <= ARDUINO_IO(12); -- MISO mirror
	ARDUINO_IO(5) <= ARDUINO_IO(13); -- SCK mirror


end top_arch;
