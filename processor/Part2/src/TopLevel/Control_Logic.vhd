library IEEE;
use IEEE.std_logic_1164.all;

entity Control_Logic is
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
        o_ImmSel      : out std_logic_vector(1 downto 0); -- 00=I, 01=U, 10=S
        o_ALU_A_Sel   : out std_logic; -- 0=ReadData1, 1=PC
        o_WriteLUI    : out std_logic  -- 1=Select U-Imm for WriteBack
    );
end entity Control_Logic;

architecture structural of Control_Logic is

    component main_decoder is
        port (
            i_Opcode     : in  std_logic_vector(6 downto 0);
 
            i_Inst_31_20 : in  std_logic_vector(11 downto 0);

            o_RegWrite   : out std_logic;
            o_ALUSrc     : out std_logic;
            o_MemWrite   : out std_logic;
            o_MemToReg   : out std_logic;
            o_Branch     : out std_logic;
            o_Jump       : out std_logic;
            o_ALUOp      : out std_logic_vector(1 downto 0);
            o_Halt       : out std_logic;
            o_WritePCSel : out std_logic;
            o_ImmSel     : out std_logic_vector(1 downto 0);
            o_ALU_A_Sel  : out std_logic;
            o_WriteLUI   : out std_logic
        );
    end component;
    component alu_decoder is
        port (
            i_ALUOp       : in  std_logic_vector(1 downto 0);
            i_Funct3      : in  std_logic_vector(2 downto 0);
            i_Funct7_bit5 : in  std_logic;
            o_ALU_Control : out std_logic_vector(3 downto 0)
        );
    end component;

    signal s_ALUOp : std_logic_vector(1 downto 0);
begin

    Main_Decoder_inst : main_decoder port map (
        i_Opcode     => i_Opcode,

        i_Inst_31_20 => i_Inst_31_20,

        o_RegWrite   => o_RegWrite,
        o_ALUSrc     => o_ALUSrc,
        o_MemWrite   => o_MemWrite,
        o_MemToReg   => o_MemToReg,
        o_Branch     => o_Branch,
        o_Jump       => o_Jump,
        o_ALUOp      => s_ALUOp,
        o_Halt       => o_Halt,
        o_WritePCSel => o_WritePCSel,
        o_ImmSel     => o_ImmSel,
        o_ALU_A_Sel  => o_ALU_A_Sel,
        o_WriteLUI   => o_WriteLUI
    );

    ALU_Decoder_inst : alu_decoder port map (
        i_ALUOp       => s_ALUOp,
        i_Funct3      => i_Funct3,
        i_Funct7_bit5 => i_Funct7(5),
        o_ALU_Control => o_ALU_Control
    );
end architecture structural;

library IEEE;
use IEEE.std_logic_1164.all;

entity main_decoder is
    port (
        i_Opcode     : in  std_logic_vector(6 downto 0);

        i_Inst_31_20 : in  std_logic_vector(11 downto 0);

        o_RegWrite   : out std_logic;
        o_ALUSrc     : out std_logic;
        o_MemWrite   : out std_logic;
        o_MemToReg   : out std_logic;
        o_Branch     : out std_logic;
        o_Jump       : out std_logic;
        o_ALUOp      : out std_logic_vector(1 downto 0);
        o_Halt       : out std_logic;
        o_WritePCSel : out std_logic;
        o_ImmSel     : out std_logic_vector(1 downto 0);
        o_ALU_A_Sel  : out std_logic;
        o_WriteLUI   : out std_logic
    );
end entity main_decoder;

architecture behavioral of main_decoder is
    constant OPCODE_R_TYPE : std_logic_vector(6 downto 0) := "0110011";
    constant OPCODE_I_TYPE : std_logic_vector(6 downto 0) := "0010011";
    constant OPCODE_LOAD   : std_logic_vector(6 downto 0) := "0000011";
    constant OPCODE_STORE  : std_logic_vector(6 downto 0) := "0100011";
    constant OPCODE_BRANCH : std_logic_vector(6 downto 0) := "1100011";
    constant OPCODE_JALR   : std_logic_vector(6 downto 0) := "1100111";
    constant OPCODE_JAL    : std_logic_vector(6 downto 0) := "1101111";
    constant OPCODE_LUI    : std_logic_vector(6 downto 0) := "0110111";
    constant OPCODE_AUIPC  : std_logic_vector(6 downto 0) := "0010111";
    constant OPCODE_SYSTEM : std_logic_vector(6 downto 0) := "1110011";


    constant FUNCT12_WFI   : std_logic_vector(11 downto 0) := "000100000101";

begin
    process(i_Opcode, i_Inst_31_20) 
    begin

        o_RegWrite <= '0';
        o_ALUSrc   <= '0';
        o_MemWrite <= '0';
        o_MemToReg <= '0';
        o_Branch   <= '0';
        o_Jump     <= '0';
        o_ALUOp    <= "00";
        o_Halt     <= '0'; 
        o_WritePCSel<= '0';
        o_ImmSel   <= "00";
        o_ALU_A_Sel<= '0';
        o_WriteLUI <= '0';

        case i_Opcode is
            when OPCODE_R_TYPE =>
                o_RegWrite <= '1'; o_ALUSrc <= '0'; o_ALUOp <= "10";
            when OPCODE_I_TYPE =>
                o_RegWrite <= '1'; o_ALUSrc <= '1'; o_ALUOp <= "11"; o_ImmSel <= "00";
            when OPCODE_LOAD =>
                o_RegWrite <= '1'; o_ALUSrc <= '1'; o_MemToReg <= '1'; o_ALUOp <= "00"; o_ImmSel <= "00";
            when OPCODE_STORE =>
                o_ALUSrc <= '1'; o_MemWrite <= '1'; o_ALUOp <= "00"; o_ImmSel <= "10";
            when OPCODE_BRANCH =>
                o_Branch <= '1'; o_ALUSrc <= '0'; o_ALUOp <= "01";
            when OPCODE_JALR =>
                o_RegWrite <= '1'; o_Jump <= '1'; o_ALUSrc <= '1'; o_WritePCSel <= '1'; o_ALUOp <= "00"; o_ImmSel <= "00";
            when OPCODE_JAL =>
                o_RegWrite <= '1'; o_Jump <= '1'; o_WritePCSel <= '1'; o_ALUOp <= "00";
            when OPCODE_LUI =>
                o_RegWrite <= '1'; o_ALUSrc <= '0'; o_ALUOp <= "00"; o_ImmSel <= "01";o_ALU_A_Sel <= '0'; o_WriteLUI <= '1';
            when OPCODE_AUIPC =>
                o_RegWrite <= '1'; o_ALUSrc <= '1'; o_ALUOp <= "00"; o_ImmSel <= "01"; o_ALU_A_Sel <= '1';

            when OPCODE_SYSTEM =>
       
                if i_Inst_31_20 = FUNCT12_WFI then
                    o_Halt <= '1';
                else
                    o_Halt <= '0';
                end if;
                o_RegWrite   <= '0';
                o_MemWrite   <= '0';
                o_Branch     <= '0';
                o_Jump       <= '0';
                o_ALUSrc     <= '0';
                o_MemToReg   <= '0';
                o_ALUOp      <= "00";
                o_WritePCSel <= '0';

          when others =>
            o_RegWrite   <= '0';
            o_ALUSrc     <= '0';
            o_MemWrite   <= '0';
            o_MemToReg   <= '0';
            o_Branch     <= '0';
            o_Jump       <= '0';
            o_ALUOp      <= "00";  
            o_Halt       <= '0';
            o_WritePCSel <= '0';
            o_ImmSel     <= "00";
            o_ALU_A_Sel  <= '0';
            o_WriteLUI   <= '0';
        end case;
    end process;
end architecture behavioral;

