-------------------------------------------------
--! @file blink_heartbeat.vhd
--! @brief Heartbeat LED generator.
--! Project : SPI + CIC Filter
--! <br>               
--! Author : Emiliano Sisinni                   
--! <br>               
--! Date : AY2023/2024                          
--! <br>               
--! Company : UniBS                             
--! <br>              
--! File : blink_heartbeat.vhd   		           
--! <br>
--! Description: Heartbeat LED Generator
--! 
--! This module generates a visible heartbeat signal to indicate
--! that the FPGA system is operational. It creates a blinking
--! pattern on an LED by using a simple counter-based approach.
--! 
--! OPERATION:
--! - Uses a 25-bit counter clocked by the system clock
--! - Counter increments on every clock cycle  
--! - LED output toggles when counter MSB (bit 24) changes
--! - For 50MHz clock: blink period = 2^25 / 50MHz ≈ 0.67 seconds
--! - Creates approximately 1.5Hz blinking frequency
--! 
--! TIMING CALCULATION:
--! Counter period = 2^25 clock cycles = 33,554,432 cycles
--! At 50MHz: Period = 33.55M / 50MHz = 0.671 seconds
--! LED toggles every 0.671s, so full on/off cycle = 1.34s
--! Blink frequency = 1/1.34s ≈ 0.75 Hz (visible heartbeat)
-------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

--! @brief Heartbeat LED generator.
--! @param CLK System clock input.
--! @param LED LED output (heartbeat).
entity blink_heartbeat is
    Port ( 
    	   CLK : in  STD_LOGIC;     -- System clock input (typically 50MHz)
           LED : out STD_LOGIC      -- LED output (heartbeat signal)
    );
end blink_heartbeat;

architecture Behavioral of blink_heartbeat is
	-- ================================================================
	-- HEARTBEAT COUNTER
	-- ================================================================ 
	-- 25-bit counter provides appropriate timing for visible LED blink
	-- Counter width calculation:
	-- - Want ~1Hz blink rate for heartbeat visibility
	-- - 50MHz clock requires large divider: 50M / desired_freq
	-- - 25 bits gives 2^25 = 33.5M cycles ≈ 0.67 second period  
	-- - LED toggles on MSB, creating ~1.5Hz visible blink rate
	signal counter_output : unsigned(24 downto 0) := (others => '0');

begin

-- ================================================================
-- COUNTER PROCESS
-- ================================================================
-- Simple free-running counter that increments on every clock cycle.
-- No reset or enable needed - runs continuously for heartbeat indication.
-- The counter will overflow and wrap around automatically.
process(CLK)
	begin
		if (rising_edge(CLK)) then		
			counter_output <= counter_output + 1;    -- Increment counter every clock cycle				
		end if;
	end process;

	-- ================================================================
	-- LED OUTPUT ASSIGNMENT
	-- ================================================================
	-- Use the MSB (bit 24) of the counter as the LED drive signal.
	-- This creates a 50% duty cycle square wave at the LED.
	-- Frequency = CLK_freq / (2^25) ≈ 50MHz / 33.5M ≈ 1.5Hz
	LED <= std_logic(counter_output(24));
	
end Behavioral;
