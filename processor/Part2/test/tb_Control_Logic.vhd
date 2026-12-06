library IEEE;
use IEEE.std_logic_1164.all;

entity tb_Control_Logic is
end entity tb_Control_Logic;

architecture behavioral of tb_Control_Logic is
    component Control_Logic is
        port (
            i_Opcode      : in  std_logic_vector(6 downto 0);
            i_Funct3      : in  std_logic_vector(2 downto 0);
            i_Funct7      : in  std_logic_vector(6 downto 0);
            i_Inst_31_20  : in  std_logic_vector(11 downto 0);
            o_RegWrite    : out std_logic;
            o_ALUSrc      : out std_logic;
            o_MemWrite    : out std_logic;
            o_MemToReg    : out std_logic;
            o_Branch      : out std_logic;
            o_Jump        : out std_logic;
            o_ALU_Control : out std_logic_vector(3 downto 0);
            o_Halt        : out std_logic;
            o_WritePCSel  : out std_logic;
            o_ImmSel      : out std_logic_vector(1 downto 0);
            o_ALU_A_Sel   : out std_logic;
            o_WriteLUI    : out std_logic
        );
    end component;

    signal s_Opcode      : std_logic_vector(6 downto 0);
    signal s_Funct3      : std_logic_vector(2 downto 0);
    signal s_Funct7      : std_logic_vector(6 downto 0);
    signal s_Inst_31_20  : std_logic_vector(11 downto 0);
    signal s_RegWrite    : std_logic;
    signal s_ALUSrc      : std_logic;
    signal s_MemWrite    : std_logic;
    signal s_MemToReg    : std_logic;
    signal s_Branch      : std_logic;
    signal s_Jump        : std_logic;
    signal s_ALU_Control : std_logic_vector(3 downto 0);
    signal s_Halt        : std_logic;
    signal s_WritePCSel  : std_logic;
    signal s_ImmSel      : std_logic_vector(1 downto 0);
    signal s_ALU_A_Sel   : std_logic;
    signal s_WriteLUI    : std_logic;

begin

    uut : Control_Logic port map (
        i_Opcode      => s_Opcode,
        i_Funct3      => s_Funct3,
        i_Funct7      => s_Funct7,
        i_Inst_31_20  => s_Inst_31_20,
        o_RegWrite    => s_RegWrite,
        o_ALUSrc      => s_ALUSrc,
        o_MemWrite    => s_MemWrite,
        o_MemToReg    => s_MemToReg,
        o_Branch      => s_Branch,
        o_Jump        => s_Jump,
        o_ALU_Control => s_ALU_Control,
        o_Halt        => s_Halt,
        o_WritePCSel  => s_WritePCSel,
        o_ImmSel      => s_ImmSel,
        o_ALU_A_Sel   => s_ALU_A_Sel,
        o_WriteLUI    => s_WriteLUI
    );

    stim_proc : process
    begin
        s_Opcode <= "0110011";
        s_Funct3 <= "000";
        s_Funct7 <= "0000000";
        s_Inst_31_20 <= (others => '0');
        wait for 10 ns;

        s_Opcode <= "0010011";
        s_Funct3 <= "000";
        wait for 10 ns;

        s_Opcode <= "0000011";
        s_Funct3 <= "010";
        wait for 10 ns;

        s_Opcode <= "0100011";
        s_Funct3 <= "010";
        wait for 10 ns;

        s_Opcode <= "1100011";
        s_Funct3 <= "000";
        wait for 10 ns;

        s_Opcode <= "1101111";
        wait for 10 ns;

        s_Opcode <= "0110111";
        wait for 10 ns;

        s_Opcode <= "1110011";
        s_Inst_31_20 <= "000100000101";
        wait for 10 ns;

        wait;
    end process;

end architecture behavioral;
