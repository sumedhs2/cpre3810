library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity riscv_processor is
    port (
        i_CLK : in std_logic;
        i_RST : in std_logic
    );
end riscv_processor;

architecture structural of riscv_processor is

    -- Updated Datapath Component
    component MySecondRISCVDatapath_updated is
        port (
            i_CLK           : in  std_logic;
            i_RST           : in  std_logic;
            i_RegWrite      : in  std_logic;
            i_ALUSrc        : in  std_logic;
            i_MemWrite      : in  std_logic;
            i_MemToReg      : in  std_logic;
            i_ALU_Sel       : in  std_logic_vector(3 downto 0);
            i_PC            : in  std_logic_vector(31 downto 0);
            i_Instruction   : in  std_logic_vector(31 downto 0);
            o_Zero          : out std_logic
        );
    end component;

    -- Control Logic Component
    component control_logic is
        port (
            i_Opcode    : in  std_logic_vector(6 downto 0);
            i_Funct3    : in  std_logic_vector(2 downto 0);
            i_Funct7    : in  std_logic_vector(6 downto 0);
            o_RegWrite  : out std_logic;
            o_ALUSrc    : out std_logic;
            o_MemWrite  : out std_logic;
            o_MemToReg  : out std_logic;
            o_Branch    : out std_logic;
            o_Jump      : out std_logic;
            o_ALUOp     : out std_logic_vector(1 downto 0)
        );
    end component;

    -- Fetch Logic Component
    component fetch_logic is
        port (
            i_CLK        : in  std_logic;
            i_RST        : in  std_logic;
            i_Branch     : in  std_logic;
            i_Jump       : in  std_logic;
            i_Zero       : in  std_logic;
            i_Imm_Branch : in  std_logic_vector(31 downto 0);
            i_Imm_Jump   : in  std_logic_vector(31 downto 0);
            o_PC         : out std_logic_vector(31 downto 0)
        );
    end component;

    -- Instruction Memory Component
    component instruction_memory is
        port (
            i_Address : in  std_logic_vector(31 downto 0);
            o_Data    : out std_logic_vector(31 downto 0)
        );
    end component;

    -- ALU Control
    signal s_ALU_Sel : std_logic_vector(3 downto 0);
    
    -- Signals
    signal s_PC             : std_logic_vector(31 downto 0);
    signal s_Instruction    : std_logic_vector(31 downto 0);
    signal s_RegWrite, s_ALUSrc, s_MemWrite, s_MemToReg, s_Branch, s_Jump, s_Zero : std_logic;
    signal s_ALUOp          : std_logic_vector(1 downto 0);
    signal s_Imm_Branch     : std_logic_vector(31 downto 0);
    signal s_Imm_Jump       : std_logic_vector(31 downto 0);


begin

    -- Fetch Logic Instance
    Fetch_inst : fetch_logic
        port map (
            i_CLK        => i_CLK,
            i_RST        => i_RST,
            i_Branch     => s_Branch,
            i_Jump       => s_Jump,
            i_Zero       => s_Zero,
            i_Imm_Branch => s_Imm_Branch, -- You will need to generate this from the instruction
            i_Imm_Jump   => s_Imm_Jump,   -- You will need to generate this from the instruction
            o_PC         => s_PC
        );
        
    -- Instruction Memory Instance
    InstrMem_inst : instruction_memory
        port map (
            i_Address => s_PC,
            o_Data    => s_Instruction
        );

    -- Control Logic Instance
    Control_inst : control_logic
        port map (
            i_Opcode   => s_Instruction(6 downto 0),
            i_Funct3   => s_Instruction(14 downto 12),
            i_Funct7   => s_Instruction(31 downto 25),
            o_RegWrite => s_RegWrite,
            o_ALUSrc   => s_ALUSrc,
            o_MemWrite => s_MemWrite,
            o_MemToReg => s_MemToReg,
            o_Branch   => s_Branch,
            o_Jump     => s_Jump,
            o_ALUOp    => s_ALUOp
        );

    -- Datapath Instance
    Datapath_inst : MySecondRISCVDatapath_updated
        port map (
            i_CLK         => i_CLK,
            i_RST         => i_RST,
            i_RegWrite    => s_RegWrite,
            i_ALUSrc      => s_ALUSrc,
            i_MemWrite    => s_MemWrite,
            i_MemToReg    => s_MemToReg,
            i_ALU_Sel     => s_ALU_Sel,
            i_PC          => s_PC,
            i_Instruction => s_Instruction,
            o_Zero        => s_Zero
        );

    -- ALU Control Logic (This is a simplified version)
    process(s_ALUOp, s_Instruction)
    begin
        case s_ALUOp is
            when "00" => s_ALU_Sel <= "0000"; -- Add for lw, sw, addi
            when "01" => s_ALU_Sel <= "0001"; -- Subtract for beq
            when "10" => -- R-type
                case s_Instruction(14 downto 12) is -- Funct3
                    when "000" => 
                        if s_Instruction(30) = '0' then
                            s_ALU_Sel <= "0000"; -- ADD
                        else
                            s_ALU_Sel <= "0001"; -- SUB
                        end if;
                    when "111" => s_ALU_Sel <= "0100"; -- AND
                    when "110" => s_ALU_Sel <= "0101"; -- OR
                    when others => s_ALU_Sel <= "0000"; -- default
                end case;
            when others => s_ALU_Sel <= "0000"; -- default
        end case;
    end process;

end structural;