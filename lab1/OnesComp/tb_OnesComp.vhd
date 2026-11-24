
library IEEE;
use IEEE.std_logic_1164.all;

entity tb_OnesComp is
end tb_OnesComp;

architecture test of tb_OnesComp is


    constant C_N : positive := 32;


    component OnesComp is
        generic (
            N : positive := 32
        );
        port (
            i_A : in  std_logic_vector(N-1 downto 0);
            o_Y : out std_logic_vector(N-1 downto 0)
        );
    end component;

    
    signal s_i_A : std_logic_vector(C_N-1 downto 0) := (others => '0');
    signal s_o_Y : std_logic_vector(C_N-1 downto 0);

begin

    
    DUT0 : OnesComp
        generic map (
            N => C_N
        )
        port map (
            i_A => s_i_A,
            o_Y => s_o_Y
        );


    P_Test_Cases : process
    begin
        -- Test Case 1: All Zeros
        s_i_A <= x"00000000";
        wait for 20 ns; -- o_Y = x"FFFFFFFF"

        -- Test Case 2: All Ones
        s_i_A <= x"FFFFFFFF";
        wait for 20 ns; -- o_Y = x"00000000"

        -- Test Case 3: Alternating 1010 pattern
        s_i_A <= x"AAAAAAAA";
        wait for 20 ns; --  o_Y = x"55555555"

        -- Test Case 4: Alternating 0101 pattern
        s_i_A <= x"55555555";
        wait for 20 ns; -- o_Y = x"AAAAAAAA"

        -- Test Case 5: Giberish
        s_i_A <= x"F0F0A5A5";
        wait for 20 ns; -- Expected o_Y = x"0F0F5A5A"
        
    


        wait;
    end process P_Test_Cases;

end test;
