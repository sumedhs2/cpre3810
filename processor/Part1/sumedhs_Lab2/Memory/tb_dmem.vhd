-- File: tb_dmem.vhd
-- Description: Testbench for the single-port RAM module 'mem'.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

-- The testbench entity is typically empty.
entity tb_dmem is
end tb_dmem;

architecture testbench of tb_dmem is

    -- (a) Component declaration for the Unit Under Test (UUT)
    component mem is
        generic (
            DATA_WIDTH : natural := 32;
            ADDR_WIDTH : natural := 10
        );
        port (
            clk  : in std_logic;
            addr : in std_logic_vector((ADDR_WIDTH - 1) downto 0);
            data : in std_logic_vector((DATA_WIDTH - 1) downto 0);
            we   : in std_logic := '1';
            q    : out std_logic_vector((DATA_WIDTH - 1) downto 0)
        );
    end component;

    -- Testbench constants
    constant C_DATA_WIDTH : natural := 32;
    constant C_ADDR_WIDTH : natural := 10;
    constant C_CLK_PERIOD : time := 10 ns;

    -- Signals to connect to the UUT instance
    signal s_clk  : std_logic := '0';
    signal s_addr : std_logic_vector((C_ADDR_WIDTH - 1) downto 0);
    signal s_data : std_logic_vector((C_DATA_WIDTH - 1) downto 0);
    signal s_we   : std_logic;
    signal s_q    : std_logic_vector((C_DATA_WIDTH - 1) downto 0);
    
    -- Define a type to store an array of data words for verification
    type t_data_array is array (0 to 9) of std_logic_vector((C_DATA_WIDTH-1) downto 0);

begin

    -- (a) Instantiate the mem module, labeled as dmem
    dmem : mem
        generic map (
            DATA_WIDTH => C_DATA_WIDTH,
            ADDR_WIDTH => C_ADDR_WIDTH
        )
        port map (
            clk  => s_clk,
            addr => s_addr,
            data => s_data,
            we   => s_we,
            q    => s_q
        );

    -- Clock generation process
    clk_process : process
    begin
        -- Generate a continuous clock signal
        loop
            s_clk <= '0';
            wait for C_CLK_PERIOD / 2;
            s_clk <= '1';
            wait for C_CLK_PERIOD / 2;
        end loop;
    end process;

    -- Stimulus and verification process
    stim_process : process
        -- Variable to hold the values read from memory for later use
        variable v_read_values : t_data_array;
    begin
        report "Starting Testbench for dmem...";
        wait for C_CLK_PERIOD;

        -- (b) Read the initial 10 values stored in memory (addresses 0 to 9)
        report "--- Step (b): Reading initial 10 values (0x000 to 0x009) ---";
        s_we <= '0'; -- Set to read mode
        for i in 0 to 9 loop
            s_addr <= std_logic_vector(to_unsigned(i, C_ADDR_WIDTH));
            wait for 1 ns; -- Wait a small delta for addr to propagate
            v_read_values(i) := s_q;
            report "Read from addr " & integer'image(i) & ": 0x" & to_hstring(s_q);
            wait until rising_edge(s_clk);
        end loop;

        wait for C_CLK_PERIOD; -- Add a small delay between test stages

        -- (c) Write those same values back to consecutive locations starting at 0x100
        report "--- Step (c): Writing 10 values to new locations (0x100 to 0x109) ---";
        s_we <= '1'; -- Set to write mode
        for i in 0 to 9 loop
            s_addr <= std_logic_vector(to_unsigned(256 + i, C_ADDR_WIDTH)); -- 0x100 = 256
            s_data <= v_read_values(i);
            report "Writing to addr " & integer'image(256 + i) & ": 0x" & to_hstring(v_read_values(i));
            wait until rising_edge(s_clk);
        end loop;
        
        -- De-assert write enable and clear data bus after writing is complete
        s_we   <= '0';
        s_data <= (others => 'X'); -- Set to 'X' to ensure it's not driving the bus
        wait for C_CLK_PERIOD;

        -- (d) Read those new values back to ensure they were written properly
        report "--- Step (d): Verifying written values (0x100 to 0x109) ---";
        s_we <= '0'; -- Ensure we are in read mode
        for i in 0 to 9 loop
            s_addr <= std_logic_vector(to_unsigned(256 + i, C_ADDR_WIDTH));
            wait for 1 ns; -- Wait for addr to propagate before checking q
            
            -- Assert that the value read back matches the value that was written
            assert s_q = v_read_values(i)
                report "VERIFICATION FAILED at addr " & integer'image(256 + i) & LF &
                       "  Expected: 0x" & to_hstring(v_read_values(i)) & LF &
                       "  Got:      0x" & to_hstring(s_q)
                severity error;

            -- Report success for clarity in the simulation log
            if s_q = v_read_values(i) then
                 report "Verification PASSED at addr " & integer'image(256 + i);
            end if;
            
            wait until rising_edge(s_clk);
        end loop;
        
        report "Testbench finished successfully.";
        -- Halt the simulation
        wait;

    end process;

end testbench;