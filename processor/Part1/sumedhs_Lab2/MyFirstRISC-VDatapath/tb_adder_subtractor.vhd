library IEEE;
use IEEE.std_logic_1164.all;

entity tb_adder_subtractor is
end tb_adder_subtractor;

architecture test of tb_adder_subtractor is

    constant C_N : positive := 32;

    component adder_subtractor is
        generic (N : positive := 32);
        port (i_A, i_B : in std_logic_vector(N-1 downto 0); i_nAdd_Sub : in std_logic;
              o_S : out std_logic_vector(N-1 downto 0); o_Cout : out std_logic);
    end component;

    signal s_A, s_B : std_logic_vector(C_N-1 downto 0);
    signal s_nAdd_Sub : std_logic;
    signal s_Sum      : std_logic_vector(C_N-1 downto 0);
    signal s_Cout     : std_logic;

begin

    DUT0 : adder_subtractor
        generic map (N => C_N)
        port map (i_A => s_A, i_B => s_B, i_nAdd_Sub => s_nAdd_Sub,
                  o_S => s_Sum, o_Cout => s_Cout);

    P_Test_Cases : process
    begin
        -- Test Case 1: Simple Addition (5 + 3)
        s_nAdd_Sub <= '0';
        s_A <= x"00000005";
        s_B <= x"00000003";
        wait for 20 ns; -- Sum = x"00000008", Cout = '0'

        -- Test Case 2: Simple Subtraction (5 - 3)
        s_nAdd_Sub <= '1';
        s_A <= x"00000005";
        s_B <= x"00000003";
        wait for 20 ns; -- Sum = x"00000002", Cout = '1'

        -- Test Case 3: Subtraction to Negative (3 - 5 = -2)
        s_nAdd_Sub <= '1';
        s_A <= x"00000003";
        s_B <= x"00000005";
        wait for 20 ns; -- Sum = x"FFFFFFFE" (-2), Cout = '0'

        -- Test Case 4: Subtraction to Zero (X - X)
        s_nAdd_Sub <= '1';
        s_A <= x"1234ABCD";
        s_B <= x"1234ABCD";
        wait for 20 ns; -- Sum = x"00000000", Cout = '1'
        
        -- Test Case 5: Addition with Carry-Out (-1 + 1)
        s_nAdd_Sub <= '0';
        s_A <= x"FFFFFFFF";
        s_B <= x"00000001";
        wait for 20 ns; -- Sum = x"00000000", Cout = '1'

        -- Test Case 6: Subtraction from Zero (0 - 5 = -5)
        s_nAdd_Sub <= '1';
        s_A <= x"00000000";
        s_B <= x"00000005";
        wait for 20 ns; -- Sum = x"FFFFFFFB" (-5), Cout = '0'

        wait;
    end process P_Test_Cases;

end test;