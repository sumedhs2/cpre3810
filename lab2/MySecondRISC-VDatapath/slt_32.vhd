library IEEE;
use IEEE.std_logic_1164.all;

entity slt_32 is
    generic (N : integer := 32);
    port (
        i_A : in  std_logic_vector(N-1 downto 0);
        i_B : in  std_logic_vector(N-1 downto 0);
        o_F : out std_logic_vector(N-1 downto 0)
    );
end entity slt_32;

architecture structural of slt_32 is
    -- Uses the adder_subtractor component you provided
    component adder_subtractor is 
		generic (N : positive := 32);
		port (i_A, i_B : in std_logic_vector(N-1 downto 0);
				i_nAdd_Sub : in std_logic; o_S : out std_logic_vector(N-1 downto 0);
				o_Cout : out std_logic);
	end component;

    signal s_sub_result : std_logic_vector(N-1 downto 0);
    signal s_unused_cout : std_logic;
    
begin
    -- Perform subtraction (A - B)
    Subtractor_inst: adder_subtractor
        generic map (N => N)
        port map (
            i_A        => i_A,
            i_B        => i_B,
            i_nAdd_Sub => '1', -- '1' for subtraction
            o_S        => s_sub_result,
            o_Cout     => s_unused_cout
        );
        
    -- If (A - B) is negative, the sign bit (MSB) is 1.
    -- SLT result is 1 if A < B.
    o_F(N-1 downto 1) <= (others => '0');
    o_F(0) <= s_sub_result(N-1);
    
end architecture structural;