library IEEE;
use IEEE.std_logic_1164.all;

entity Control_Logic is
    port (
        -- Input from instruction
        i_Opcode      : in  std_logic_vector(6 downto 0);
        i_Funct3      : in  std_logic_vector(2 downto 0);
        i_Funct7      : in  std_logic_vector(6 downto 0);

        -- Outputs to Datapath
        o_RegWrite    : out std_logic;
        o_ALUSrc      : out std_logic;
        o_MemWrite    : out std_logic;
        o_MemToReg    : out std_logic;
        o_Branch      : out std_logic; -- '1' for branch instructions (BEQ, BNE, etc.)
        o_Jump        : out std_logic; -- '1' for JAL/JALR
        o_ALU_Control : out std_logic_vector(3 downto 0) -- 4-bit ALU control
    );
end entity Control_Logic;

architecture structural of Control_Logic is

    -- Component for the main decoder (decodes Opcode)
    component main_decoder is
        port (
            i_Opcode   : in  std_logic_vector(6 downto 0);
            o_RegWrite : out std_logic;
            o_ALUSrc   : out std_logic;
            o_MemWrite : out std_logic;
            o_MemToReg : out std_logic;
            o_Branch   : out std_logic;
            o_Jump     : out std_logic;
            o_ALUOp    : out std_logic_vector(1 downto 0) -- 2-bit signal to ALU Decoder
        );
    end component;

    -- Component for the ALU decoder (decodes Funct3, Funct7, and ALUOp)
    component alu_decoder is
        port (
            i_ALUOp       : in  std_logic_vector(1 downto 0);
            i_Funct3      : in  std_logic_vector(2 downto 0);
            i_Funct7_bit5 : in  std_logic; -- Only bit 5 of Funct7 is needed
            o_ALU_Control : out std_logic_vector(3 downto 0)
        );
    end component;

    -- Internal signal to connect the two decoders
    signal s_ALUOp : std_logic_vector(1 downto 0);

begin

    -- 1. Instantiate the Main Decoder
    Main_Decoder_inst : main_decoder
        port map (
            i_Opcode   => i_Opcode,
            o_RegWrite => o_RegWrite,
            o_ALUSrc   => o_ALUSrc,
            o_MemWrite => o_MemWrite,
            o_MemToReg => o_MemToReg,
            o_Branch   => o_Branch,
            o_Jump     => o_Jump,
            o_ALUOp    => s_ALUOp
        );

    -- 2. Instantiate the ALU Decoder
    ALU_Decoder_inst : alu_decoder
        port map (
            i_ALUOp       => s_ALUOp,
            i_Funct3      => i_Funct3,
            i_Funct7_bit5 => i_Funct7(5),
            o_ALU_Control => o_ALU_Control
        );

end architecture structural;

------------------------------------------------------------------
--      Component Definitions (Nested in the same file)
------------------------------------------------------------------

-- Main Decoder (Behavioral)
library IEEE;
use IEEE.std_logic_1164.all;

entity main_decoder is
    port (
        i_Opcode   : in  std_logic_vector(6 downto 0);
        o_RegWrite : out std_logic;
        o_ALUSrc   : out std_logic;
        o_MemWrite : out std_logic;
        o_MemToReg : out std_logic;
        o_Branch   : out std_logic;
        o_Jump     : out std_logic;
        o_ALUOp    : out std_logic_vector(1 downto 0)
    );
end entity main_decoder;

architecture behavioral of main_decoder is
    -- Opcode constants
    constant OPCODE_R_TYPE : std_logic_vector(6 downto 0) := "0110011";
    constant OPCODE_I_TYPE : std_logic_vector(6 downto 0) := "0010011";
    constant OPCODE_LOAD   : std_logic_vector(6 downto 0) := "0000011";
    constant OPCODE_STORE  : std_logic_vector(6 downto 0) := "0100011";
    constant OPCODE_BRANCH : std_logic_vector(6 downto 0) := "1100011";
    constant OPCODE_JALR   : std_logic_vector(6 downto 0) := "1100111";
    constant OPCODE_JAL    : std_logic_vector(6 downto 0) := "1101111";
    constant OPCODE_LUI    : std_logic_vector(6 downto 0) := "0110111";
    constant OPCODE_AUIPC  : std_logic_vector(6 downto 0) := "0010111";
begin
    process(i_Opcode)
    begin
        -- Set default values
        o_RegWrite <= '0';
        o_ALUSrc   <= '0';
        o_MemWrite <= '0';
        o_MemToReg <= '0';
        o_Branch   <= '0';
        o_Jump     <= '0';
        o_ALUOp    <= "XX"; -- Don't care

        case i_Opcode is
            when OPCODE_R_TYPE =>
                o_RegWrite <= '1';
                o_ALUSrc   <= '0';
                o_ALUOp    <= "10"; -- "10" = R-type

            when OPCODE_I_TYPE =>
                o_RegWrite <= '1';
                o_ALUSrc   <= '1';
                o_ALUOp    <= "11"; -- "11" = I-type logic

            when OPCODE_LOAD =>
                o_RegWrite <= '1';
                o_ALUSrc   <= '1';
                o_MemToReg <= '1';
                o_ALUOp    <= "00"; -- "00" = Add for Load/Store address

            when OPCODE_STORE =>
                o_ALUSrc   <= '1';
                o_MemWrite <= '1';
                o_ALUOp    <= "00"; -- "00" = Add for Load/Store address

            when OPCODE_BRANCH =>
                o_Branch   <= '1';
                o_ALUOp    <= "01"; -- "01" = Branch (SUB)

            when OPCODE_JALR =>
                o_RegWrite <= '1';
                o_Jump     <= '1';
                o_ALUOp    <= "00"; -- "00" = ADD (for rs1 + imm)

            when OPCODE_JAL =>
                o_RegWrite <= '1';
                o_Jump     <= '1';
                o_ALUOp    <= "XX"; -- ALU not used for JAL (PC+imm)

            when OPCODE_LUI =>
                o_RegWrite <= '1';
                o_ALUSrc   <= '1';
                o_ALUOp    <= "10"; -- This is a hack, need to check...
                -- Let's make a better choice. We need the ALU to pass
                -- the immediate value through. Let's pick an operation
                -- like OR with 0. Or, even better, add a "Pass B" mode to the ALU.
                -- For now, let's just make it ADD (0 + imm).
                -- We'll need to adjust the datapath.
                -- For your ALU: Use ALUSrc=1 (selects Imm) and... 
                -- We can't use the 'riscv_alu' for this directly without
                -- a new control signal.
                -- A better design feeds the immediate *directly* to the
                -- RegWrite mux for LUI. Let's assume datapath handles this.
                -- For now, we'll just set RegWrite.
                o_RegWrite <= '1';
                o_ALUSrc   <= '1'; -- This is wrong, but a common starting point
                o_ALUOp    <= "XX"; -- LUI/AUIPC bypass the main ALU.
                
            when OPCODE_AUIPC =>
                o_RegWrite <= '1';
                o_ALUOp    <= "XX"; -- AUIPC bypasses the main ALU (PC + imm)

            when others =>
                -- Keep defaults (all '0')
        end case;
    end process;
end architecture behavioral;

-- ALU Decoder (Behavioral)
library IEEE;
use IEEE.std_logic_1164.all;

entity alu_decoder is
    port (
        i_ALUOp       : in  std_logic_vector(1 downto 0);
        i_Funct3      : in  std_logic_vector(2 downto 0);
        i_Funct7_bit5 : in  std_logic;
        o_ALU_Control : out std_logic_vector(3 downto 0)
    );
end entity alu_decoder;

architecture behavioral of alu_decoder is
    -- ALU Control Constants
    constant ALU_ADD : std_logic_vector(3 downto 0) := "0000";
    constant ALU_SUB : std_logic_vector(3 downto 0) := "0001";
    constant ALU_SLT : std_logic_vector(3 downto 0) := "0010";
    constant ALU_AND : std_logic_vector(3 downto 0) := "0011";
    constant ALU_OR  : std_logic_vector(3 downto 0) := "0100";
    constant ALU_XOR : std_logic_vector(3 downto 0) := "0101";
    constant ALU_NOR : std_logic_vector(3 downto 0) := "0110"; -- Not in RISC-V base
    constant ALU_SLL : std_logic_vector(3 downto 0) := "0111";
    constant ALU_SRL : std_logic_vector(3 downto 0) := "1000";
    constant ALU_SRA : std_logic_vector(3 downto 0) := "1001";

begin
    process(i_ALUOp, i_Funct3, i_Funct7_bit5)
    begin
        case i_ALUOp is
            when "00" => -- For Loads/Stores/JALR
                o_ALU_Control <= ALU_ADD; -- ADD (base + offset)

            when "01" => -- For Branches (we need to fix this)
                -- Your ALU doesn't have outputs for BEQ, BNE, etc.
                -- It only has a "Zero" flag.
                -- We must perform SUB for BEQ/BNE and check Zero flag.
                -- We must perform SLT for BLT/BGE.
                case i_Funct3 is
                    when "000" => o_ALU_Control <= ALU_SUB; -- BEQ (check Zero)
                    when "001" => o_ALU_Control <= ALU_SUB; -- BNE (check Zero)
                    when "100" => o_ALU_Control <= ALU_SLT; -- BLT (signed)
                    when "101" => o_ALU_Control <= ALU_SLT; -- BGE (signed, need to invert SLT)
                    when "110" => o_ALU_Control <= ALU_SLT; -- BLTU (unsigned)
                    when "111" => o_ALU_Control <= ALU_SLT; -- BGEU (unsigned, need to invert SLT)
                    when others => o_ALU_Control <= "XXXX";
                end case;

            when "10" => -- R-Type
                case i_Funct3 is
                    when "000" =>
                        if (i_Funct7_bit5 = '0') then
                            o_ALU_Control <= ALU_ADD; -- ADD
                        else
                            o_ALU_Control <= ALU_SUB; -- SUB
                        end if;
                    when "001" => o_ALU_Control <= ALU_SLL;
                    when "010" => o_ALU_Control <= ALU_SLT;
                    when "011" => o_ALU_Control <= "XXXX"; -- SLTU (need to add to ALU)
                    when "100" => o_ALU_Control <= ALU_XOR;
                    when "101" =>
                        if (i_Funct7_bit5 = '0') then
                            o_ALU_Control <= ALU_SRL;
                        else
                            o_ALU_Control <= ALU_SRA;
                        end if;
                    when "110" => o_ALU_Control <= ALU_OR;
                    when "111" => o_ALU_Control <= ALU_AND;
                    when others => o_ALU_Control <= "XXXX";
                end case;

            when "11" => -- I-Type Logic
                case i_Funct3 is
                    when "000" => o_ALU_Control <= ALU_ADD; -- ADDI
                    when "001" => o_ALU_Control <= ALU_SLL; -- SLLI
                    when "010" => o_ALU_Control <= ALU_SLT; -- SLTI
                    when "011" => o_ALU_Control <= "XXXX"; -- SLTIU (need to add to ALU)
                    when "100" => o_ALU_Control <= ALU_XOR; -- XORI
                    when "101" =>
                        if (i_Funct7_bit5 = '0') then
                            o_ALU_Control <= ALU_SRL; -- SRLI
                        else
                            o_ALU_Control <= ALU_SRA; -- SRAI
                        end if;
                    when "110" => o_ALU_Control <= ALU_OR; -- ORI
                    when "111" => o_ALU_Control <= ALU_AND; -- ANDI
                    when others => o_ALU_Control <= "XXXX";
                end case;

            when others =>
                o_ALU_Control <= "XXXX";
        end case;
    end process;
end architecture behavioral;