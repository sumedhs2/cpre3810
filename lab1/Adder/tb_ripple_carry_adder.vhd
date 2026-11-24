library IEEE;
use IEEE.std_logic_1164.all;

entity tb_ripple_carry_adder is
end tb_ripple_carry_adder;

architecture test of tb_ripple_carry_adder is

    constant C_N : positive := 32;

    component ripple_carry_adder is
        generic (
            N : positive := 32
        );
        port (
            i_A    : in  std_logic_vector(N-1 downto 0);
            i_B    : in  std_logic_vector(N-1 downto 0);
            i_Cin  : in  std_logic;
            o_S    : out std_logic_vector(N-1 downto 0);
            o_Cout : out std_logic
        );
    end component;

    signal s_A, s_B : std_logic_vector(C_N-1 downto 0);
    signal s_Cin    : std_logic;
    signal s_Sum    : std_logic_vector(C_N-1 downto 0);
    signal s_Cout   : std_logic;

begin

    
    DUT0 : ripple_carry_adder
        generic map (N => C_N)
        port map (
            i_A    => s_A,
            i_B    => s_B,
            i_Cin  => s_Cin,
            o_S    => s_Sum,
            o_Cout => s_Cout
        );
        
    
    P_Test_Cases : process
    begin
        -- Test Case 1: Simple Addition
        s_A   <= x"00000001";
        s_B   <= x"00000001";
        s_Cin <= '0';
        wait for 20 ns; -- Sum = x"00000002", Cout = '0'

        -- Test Case 2: Overflow
        s_A   <= x"FFFFFFFF";
        s_B   <= x"00000001";
        s_Cin <= '0';
        wait for 20 ns; -- Sum = x"00000000", Cout = '1'

        -- Test Case 3: BS
        s_A   <= x"12345678";
        s_B   <= x"87654321";
        s_Cin <= '1';
        wait for 20 ns; -- Sum = x"9999999A", Cout = '0'
        
        
        wait;
    end process P_Test_Cases;

end test;