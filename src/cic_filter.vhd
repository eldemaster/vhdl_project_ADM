library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

--! @file cic_filter.vhd
--! @brief CIC interpolator (N=5 stages, R=4) with enable-driven sample timing.
--! @details
--!  - Uses 5 comb stages and 5 integrator stages (fixed in this design).
--!  - Interpolation factor R=4 is implemented by zero insertion and a 4-cycle FSM.
--!  - Input width is generic (Nbit). Internal width grows by +10 bits.
--! @param Nbit Input sample width in bits.
--! @param clk System clock.
--! @param reset Synchronous reset.
--! @param en Data-valid pulse (one per input sample).
--! @param input Input sample.
--! @param output Scaled output sample.
entity cic_filter is

	generic(
		Nbit : integer := 16  -- Input sample width (bits)
	);
	port (
		clk     : in   std_logic;  -- System clock
		reset   : in   std_logic;  -- Synchronous reset
        en      : in   std_logic; -- Data valid pulse (one per input sample)
		input   : in   std_logic_vector(Nbit-1 downto 0);  -- Input sample
		output  : out  std_logic_vector(Nbit-1 downto 0)   -- Scaled output
	);

end cic_filter;

architecture cic_filter_arch1 of cic_filter is

component comb_stages is
	generic(Nbit : integer);
	port (
		clk          : in   std_logic;
		comb_enabler : in   std_logic;
		reset        : in   std_logic;
		input        : in   std_logic_vector(Nbit-1 downto 0);
		output       : out  std_logic_vector(Nbit+5-1 downto 0)
	);
end component comb_stages;


component integrator_stages is
	generic(Nbit : integer);
	port (
		clk     : in   std_logic;
        enabler : in   std_logic;
		reset   : in   std_logic;
		input   : in   std_logic_vector(Nbit+5-1 downto 0);
		output	: out  std_logic_vector(Nbit+10-1 downto 0)
	);
end component integrator_stages;


component zeroInsertionSampler is
	generic(Nbit : integer);
	port (
		enabler     : in  std_logic;
		inputData   : in  std_logic_vector(Nbit-1 downto 0);
		outputData  : out std_logic_vector(Nbit-1 downto 0)
	);
end component zeroInsertionSampler;

signal out_comb   : std_logic_vector (Nbit+4 downto 0);  -- +5 bits after combs
signal out_z_i    : std_logic_vector (Nbit+4 downto 0);  -- zero-inserted stream
signal out_integr : std_logic_vector (Nbit+9 downto 0);  -- +10 bits after integrators

signal comb_enabler       : std_logic;
signal integrator_enabler : std_logic;
signal state_cnt          : integer range 0 to 4 := 0;


begin

    -- FSM controls enable pulses for comb/integrator.
    -- For each input sample (en pulse), perform R=4 interpolation cycles:
    -- 1) Enable comb + integrator (zero insertion passes data)
    -- 2) Enable integrator only (zero insertion passes 0)
    -- 3) Enable integrator only (zero insertion passes 0)
    -- 4) Enable integrator only (zero insertion passes 0)
	cicFilterProcess: process(clk)
	begin
		if (rising_edge(clk)) then
			if (reset = '1') then
				state_cnt <= 0;
				comb_enabler <= '0';
                integrator_enabler <= '0';
			else
                -- Default disable
                comb_enabler <= '0';
                integrator_enabler <= '0';

                case state_cnt is
                    when 0 => -- Idle, wait for enable
                        if en = '1' then
                            state_cnt <= 1;
                            -- Start immediately? No, align to next clock for clean enable
                        end if;
                    when 1 =>
                        comb_enabler <= '1';
                        integrator_enabler <= '1';
                        state_cnt <= 2;
                    when 2 =>
                        comb_enabler <= '0';
                        integrator_enabler <= '1';
                        state_cnt <= 3;
                    when 3 =>
                        comb_enabler <= '0';
                        integrator_enabler <= '1';
                        state_cnt <= 4;
                    when 4 =>
                        comb_enabler <= '0';
                        integrator_enabler <= '1';
                        state_cnt <= 0; -- Return to idle
                end case;
			end if;
		end if;
	end process cicFilterProcess;

	-- Comb -> Zero insertion -> Integrator cascade
	c_s: comb_stages generic map(Nbit => Nbit) port map (clk, comb_enabler, reset, input, out_comb);
	z_i: zeroInsertionSampler generic map(Nbit => Nbit+5) port map (comb_enabler, out_comb, out_z_i);
	i_s: integrator_stages generic map(Nbit => Nbit) port map (clk, integrator_enabler, reset, out_z_i, out_integr);

	-- Output scaling: drop 8 LSB and limit MSB to fit Nbit output width.
	output <= out_integr(Nbit+7 downto 8);

end cic_filter_arch1;
