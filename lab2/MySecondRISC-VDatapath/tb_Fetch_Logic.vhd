library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_Fetch_Logic is
end tb_Fetch_Logic;

architecture test of tb_Fetch_Logic is

    -- Define the constant here for the testbench
    constant DATA_WIDTH : integer := 32;

    -- Component Declaration for the Unit Under Test (UUT)
    component Fetch_Logic is
        generic (
            DATA_WIDTH : integer := 32
        );
        port (
            i_CLK       : in  std_logic;
            i_RST       : in  std_logic;
            i_Take_Branch : in  std_logic; 
            i_Branch_Target_Addr : in  std_logic_vector(DATA_WIDTH-1 downto 0);
            o_PC        : out std_logic_vector(DATA_WIDTH-1 downto 0);
            o_PC_plus_4 : out std_logic_vector(DATA_WIDTH-1 downto 0)
        );
    end component;

    -- Testbench signals
    signal s_CLK       : std_logic := '0';
    signal s_RST       : std_logic;
    signal s_Take_Branch : std_logic := '0';
    signal s_Branch_Target_Addr : std_logic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
    
    signal s_PC        : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal s_PC_plus_4 : std_logic_vector(DATA_WIDTH-1 downto 0);

    -- Clock constant
    constant CLK_PERIOD : time := 10 ns;

    -- Test signal
    signal s_Test_Done : std_logic := '0';

begin

    -- Instantiate the Unit Under Test (UUT)
    UUT : Fetch_Logic
        generic map (
            DATA_WIDTH => DATA_WIDTH
        )
        port map (
            i_CLK                => s_CLK,
            i_RST                => s_RST,
            i_Take_Branch        => s_Take_Branch,
            i_Branch_Target_Addr => s_Branch_Target_Addr,
            o_PC                 => s_PC,
            o_PC_plus_4          => s_PC_plus_4
        );

    -- Clock generation process
    -- Rising edges at 10ns, 20ns, 30ns...
    -- Falling edges at 5ns, 15ns, 25ns...
    clk_gen_proc : process
    begin
        if s_Test_Done = '0' then
            s_CLK <= '0';
            wait for CLK_PERIOD / 2;
            s_CLK <= '1';
            wait for CLK_PERIOD / 2;
        else
            wait;
        end if;
    end process;


-- Stimulus Process
    stim_proc : process
        variable v_Expected_PC : unsigned(DATA_WIDTH-1 downto 0);
begin
        report "Starting Fetch Logic Testbench...";
-- 1. Apply Reset
        s_RST <= '1';
        wait until falling_edge(s_CLK);
-- Wait for t=5ns
        s_RST <= '0';
        v_Expected_PC := (others => '0');
wait until rising_edge(s_CLK); -- First edge after reset (t=10ns)
        wait for 1 ps; -- <<< FIX: Wait for DUT register to update
        assert s_PC = std_logic_vector(v_Expected_PC) 
            report "Reset FAILED. Expected 0 but got " & integer'image(to_integer(unsigned(s_PC))) severity error;
-- 2. Test PC + 4 incrementing
        report "Testing PC + 4 incrementing...";
-- At t=15ns (falling edge), set signals for t=20ns
        wait until falling_edge(s_CLK);
s_Take_Branch <= '0';
        v_Expected_PC := to_unsigned(4, DATA_WIDTH);

        -- At t=20ns (rising edge), check PC
        wait until rising_edge(s_CLK);
        wait for 1 ps; -- <<< FIX: Wait for DUT register to update
assert s_PC = std_logic_vector(v_Expected_PC) 
            report "PC check (4) FAILED. Expected " & integer'image(to_integer(v_Expected_PC)) & " but got " & integer'image(to_integer(unsigned(s_PC))) severity error;
-- At t=25ns (falling edge), set signals for t=30ns
        wait until falling_edge(s_CLK);
v_Expected_PC := to_unsigned(8, DATA_WIDTH);
        
        -- At t=30ns (rising edge), check PC
        wait until rising_edge(s_CLK);
        wait for 1 ps; -- <<< FIX: Wait for DUT register to update
assert s_PC = std_logic_vector(v_Expected_PC) 
            report "PC check (8) FAILED. Expected " & integer'image(to_integer(v_Expected_PC)) & " but got " & integer'image(to_integer(unsigned(s_PC))) severity error;
-- At t=35ns (falling edge), set signals for t=40ns
        wait until falling_edge(s_CLK);
v_Expected_PC := to_unsigned(12, DATA_WIDTH);

        -- At t=40ns (rising edge), check PC
        wait until rising_edge(s_CLK);
        wait for 1 ps; -- <<< FIX: Wait for DUT register to update
assert s_PC = std_logic_vector(v_Expected_PC) 
            report "PC check (12) FAILED. Expected " & integer'image(to_integer(v_Expected_PC)) & " but got " & integer'image(to_integer(unsigned(s_PC))) severity error;
-- 3. Test Branch Taken
        report "Testing Branch Taken...";
-- At t=45ns (falling edge), set signals for t=50ns
        wait until falling_edge(s_CLK);
s_Take_Branch <= '1';
        s_Branch_Target_Addr <= x"0000_F00D";
        v_Expected_PC := to_unsigned(61453, DATA_WIDTH);
-- 0xF00D

        -- At t=50ns (rising edge), check PC
        wait until rising_edge(s_CLK);
        wait for 1 ps; -- <<< FIX: Wait for DUT register to update
assert s_PC = std_logic_vector(v_Expected_PC) 
            report "Branch Taken FAILED. Expected " & integer'image(to_integer(v_Expected_PC)) & " but got " & integer'image(to_integer(unsigned(s_PC))) severity error;
-- 4. Test PC incrementing after branch
        report "Testing PC incrementing after branch...";
-- At t=55ns (falling edge), set signals for t=60ns
        wait until falling_edge(s_CLK);
s_Take_Branch <= '0'; -- De-assert branch
        v_Expected_PC := to_unsigned(61457, DATA_WIDTH);
-- 61453 + 4

        -- At t=60ns (rising edge), check PC
        wait until rising_edge(s_CLK);
        wait for 1 ps; -- <<< FIX: Wait for DUT register to update
assert s_PC = std_logic_vector(v_Expected_PC) 
            report "Post-branch increment (61457) FAILED. Expected " & integer'image(to_integer(v_Expected_PC)) & " but got " & integer'image(to_integer(unsigned(s_PC))) severity error;
-- At t=65ns (falling edge), set signals for t=70ns
        wait until falling_edge(s_CLK);
v_Expected_PC := to_unsigned(61461, DATA_WIDTH); -- 61457 + 4
        
        -- At t=70ns (rising edge), check PC
        wait until rising_edge(s_CLK);
        wait for 1 ps; -- <<< FIX: Wait for DUT register to update
assert s_PC = std_logic_vector(v_Expected_PC) 
            report "Post-branch increment (61461) FAILED. Expected " & integer'image(to_integer(v_Expected_PC)) & " but got " & integer'image(to_integer(unsigned(s_PC))) severity error;
report "Fetch Logic Testbench Finished.";
        s_Test_Done <= '1';
        wait;
    end process;

end test;
