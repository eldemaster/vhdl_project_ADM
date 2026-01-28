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
--! File : basic_spi.vhd   	      	           
-------------------------------------------------

----------------------------------------------------------------------------------
-- Basic SPI implementation. Uses SPI Mode 1 (CPOL=0, CPHA=1) in spi.vhd.
-- Data flow: SPI -> CIC filter -> SPI (next transaction).
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
-- use IEEE.STD_LOGIC_UNSIGNED.ALL;
use ieee.numeric_std.ALL;

--! @file basic_spi.vhd
--! @brief SPI interface + CIC filter chain.
--! @details
--!  - Receives DATA_W-bit samples over SPI.
--!  - Triggers CIC filter on each completed word (wr pulse).
--!  - Returns filtered data on the next SPI transaction.
--! @note Uses spi.vhd (Mode 1, no CS). Use spi_slave_robust for Mode 0 with CS.
--! @param ADDR_W Unused address width (legacy).
--! @param DATA_W Data width in bits.
--! @param Nbit log2(DATA_W).
--! @param OSC_FPGA System clock.
--! @param PB Pushbuttons (PB(0) used for reset).
--! @param SYS_SPI_MOSI SPI MOSI.
--! @param SYS_SPI_SCK SPI SCK.
--! @param SYS_SPI_MISO SPI MISO.
--! @param LED Status LEDs.
entity basic_spi is
generic(
			ADDR_W 	: integer	:= 3;				-- data width in bits
			DATA_W 	: integer	:= 8;				-- data width in bits
			Nbit 	: integer	:= 3 					-- log2(data width)
			);
port( OSC_FPGA : in std_logic;
		PB : in std_logic_vector(1 downto 0);
		SYS_SPI_MOSI : in std_logic;
		SYS_SPI_SCK : in std_logic;
		SYS_SPI_MISO: out std_logic;
		LED : out std_logic_vector(1 downto 0) := (others => '0')
);
end basic_spi;

architecture Behavioral of basic_spi is
	
	signal pb0_synchronizer: std_logic_vector(2 downto 0);
	signal reset:std_logic; -- Synchronous reset derived from PB(0)
	signal newdata:std_logic; -- Pulse when a full SPI word is received
	signal data_in:std_logic_vector(DATA_W-1 downto 0); -- Filtered data to SPI
	signal data_out:std_logic_vector(DATA_W-1 downto 0); -- Raw data from SPI
	
begin
	
	blink_hb : entity work.blink_heartbeat port map(CLK => OSC_FPGA, LED => LED(0));

	-- CIC filter: enabled on each SPI word reception
	spi_cic: entity work.cic_filter
	generic map (
		Nbit => DATA_W -- CIC filter generic Nbit corresponds to data width
	)
	port map(
		reset => reset,			
		clk => OSC_FPGA,
		en => newdata,     -- enable signal (was enable in FIR)
		input => data_out, -- filter input (from SPI master)
		output => data_in  -- filter output (to SPI master)
	);

	-- SPI slave (Mode 1 in spi.vhd)
	spi: entity work.spi
		GENERIC MAP (
			DATA_W 	=> DATA_W, 			-- data width in bits
			Nbit 	=> Nbit 			-- log2(data width)
		)
		PORT MAP (
		clk => OSC_FPGA,
        reset => reset,
        data_in => data_in,  -- written to master (filtered data)
        data_out => data_out, -- read from master (raw data)
        rd => open,
        wr => newdata,
        SCK => SYS_SPI_SCK,
        MOSI => SYS_SPI_MOSI,
        MISO => SYS_SPI_MISO
	);
	
	process(OSC_FPGA, PB)
	begin
		if (rising_edge(OSC_FPGA)) then
		
			-- Synch the pushbutton and generate a reset signal
			pb0_synchronizer(2 downto 1) <= pb0_synchronizer(1 downto 0);
			pb0_synchronizer(0) <= PB(0);
		
			if pb0_synchronizer(2 downto 1) = "01" then
				-- Rising edge is button release
				LED(1) <= '0';
				reset <= '1';
			elsif (reset = '1') then
				LED(1) <= '1';
				reset <= '0';
			end if;
		end if;
	end process ;

end Behavioral;
