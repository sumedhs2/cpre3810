library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_riscv_alu is
end entity tb_riscv_alu;

architecture behavioral of tb_riscv_alu is

    constant N_TB : integer := 32;


    component riscv_alu is
        generic (N : integer := 32);
        port ( 
            i_A       : in  std_logic_vector(N-1 downto 0);
            i_B       : in  std_logic_vector(N-1 downto 0);
            i_ALU_Sel : in  std_logic_vector(3 downto 0);
            o_F       : out std_logic_vector(N-1 downto 0);
            o_Zero    : out std_logic
        );
    end component;

    constant ALU_ADD  : std_logic_vector(3 downto 0) := "0000";
    constant ALU_SUB  : std_logic_vector(3 downto 0) := "0001";
    constant ALU_SLT  : std_logic_vector(3 downto 0) := "0010";
    constant ALU_AND  : std_logic_vector(3 downto 0) := "0011";
    constant ALU_OR   : std_logic_vector(3 downto 0) := "0100";
    constant ALU_XOR  : std_logic_vector(3 downto 0) := "0101";
    constant ALU_NOR  : std_logic_vector(3 downto 0) := "0110";
    constant ALU_SLL  : std_logic_vector(3 downto 0) := "0111";
    constant ALU_SRL  : std_logic_vector(3 downto 0) := "1000";
    constant ALU_SRA  : std_logic_vector(3 downto 0) := "1001";
    constant ALU_SLTU : std_logic_vector(3 downto 0) := "1010";

    signal s_A       : std_logic_vector(N_TB-1 downto 0);
    signal s_B       : std_logic_vector(N_TB-1 downto 0);
    signal s_ALU_Sel : std_logic_vector(3 downto 0);
    signal s_F       : std_logic_vector(N_TB-1 downto 0);
    signal s_Zero    : std_logic;

begin

    uut : riscv_alu
        generic map ( N => N_TB )
        port map (
            i_A       => s_A,
            i_B       => s_B,
            i_ALU_Sel => s_ALU_Sel,
            o_F       => s_F,
            o_Zero    => s_Zero
        );


    stim_proc : process
    begin
        -- ADD (5 + 10 = 15)
        s_A       <= std_logic_vector(to_signed(5, N_TB));
        s_B       <= std_logic_vector(to_signed(10, N_TB));
        s_ALU_Sel <= ALU_ADD;
        wait for 10 ns;

        --SUB (10 - 5 = 5)
        s_A       <= std_logic_vector(to_signed(10, N_TB));
        s_B       <= std_logic_vector(to_signed(5, N_TB));
        s_ALU_Sel <= ALU_SUB;
        wait for 10 ns; 
        -- SUB(10 - 10 = 0)
        s_A       <= std_logic_vector(to_signed(10, N_TB));
        s_B       <= std_logic_vector(to_signed(10, N_TB));
        s_ALU_Sel <= ALU_SUB;
        wait for 10 ns; 

        -- AND (x"FFFF0000" AND x"00FFFF00" = x"00FF0000")
        s_A       <= x"FFFF0000";
        s_B       <= x"00FFFF00";
        s_ALU_Sel <= ALU_AND;
        wait for 10 ns; 
        
        -- SLL (x"00000001" << 2 = x"00000004")
        s_A       <= x"00000001";
        s_B       <= std_logic_vector(to_signed(2, N_TB)); 
        s_ALU_Sel <= ALU_SLL;
        wait for 10 ns;

        --  SLT (5 < 10 = 1) 
        s_A       <= std_logic_vector(to_signed(5, N_TB));
        s_B       <= std_logic_vector(to_signed(10, N_TB));
        s_ALU_Sel <= ALU_SLT;
        wait for 10 ns; 

        --  SLTU (-1  < 5 = 0) 
        s_A       <= x"FFFFFFFF"; 
        s_B       <= std_logic_vector(to_signed(5, N_TB));
        s_ALU_Sel <= ALU_SLTU;
        wait for 10 ns; 

        wait;
    end process;

end architecture behavioral;

