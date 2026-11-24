library ieee;
use ieee.std_logic_1164.all;

entity MySecondRISCVDatapath_updated is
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
end MySecondRISCVDatapath_updated;

architecture structural of MySecondRISCVDatapath_updated is

    -- Components
    component register_file is
        port(
            i_CLK       : in  std_logic;
            i_RST       : in  std_logic;
            i_RegWrite  : in  std_logic;
            i_rs1_addr  : in  std_logic_vector(4 downto 0);
            i_rs2_addr  : in  std_logic_vector(4 downto 0);
            i_rd_addr   : in  std_logic_vector(4 downto 0);
            i_WriteData : in  std_logic_vector(31 downto 0);
            o_ReadData1 : out std_logic_vector(31 downto 0);
            o_ReadData2 : out std_logic_vector(31 downto 0)
        );
    end component;

    component riscv_alu is
        port (
            i_A      : in  std_logic_vector(31 downto 0);
            i_B      : in  std_logic_vector(31 downto 0);
            i_ALU_Sel: in  std_logic_vector(3 downto 0);
            o_F      : out std_logic_vector(31 downto 0);
            o_Zero   : out std_logic
        );
    end component;

    component extender_12_to_32 is
        port (
            data_in  : in  std_logic_vector(11 downto 0);
            sign_ext : in  std_logic;
            data_out : out std_logic_vector(31 downto 0)
        );
    end component;

    component mem is
        generic (
            DATA_WIDTH : natural := 32;
            ADDR_WIDTH : natural := 10
        );
        port (
            clk  : in  std_logic;
            addr : in  std_logic_vector((ADDR_WIDTH-1) downto 0);
            data : in  std_logic_vector((DATA_WIDTH-1) downto 0);
            we   : in  std_logic;
            q    : out std_logic_vector((DATA_WIDTH -1) downto 0)
        );
    end component;

    component my_mux2t1_N is
        generic(N : integer := 32);
        port(
            i_S  : in  std_logic;
            i_D0 : in  std_logic_vector(N-1 downto 0);
            i_D1 : in  std_logic_vector(N-1 downto 0);
            o_O  : out std_logic_vector(N-1 downto 0)
        );
    end component;

    -- Signals
    signal s_ReadData1, s_ReadData2 : std_logic_vector(31 downto 0);
    signal s_Extended_Imm          : std_logic_vector(31 downto 0);
    signal s_ALU_Result            : std_logic_vector(31 downto 0);
    signal s_Mem_Read_Data         : std_logic_vector(31 downto 0);
    signal s_Write_Back_Data       : std_logic_vector(31 downto 0);
    signal s_ALU_B                 : std_logic_vector(31 downto 0);
    
begin

    -- Register File
    RegFile_inst : register_file
        port map (
            i_CLK       => i_CLK,
            i_RST       => i_RST,
            i_RegWrite  => i_RegWrite,
            i_rs1_addr  => i_Instruction(19 downto 15),
            i_rs2_addr  => i_Instruction(24 downto 20),
            i_rd_addr   => i_Instruction(11 downto 7),
            i_WriteData => s_Write_Back_Data,
            o_ReadData1 => s_ReadData1,
            o_ReadData2 => s_ReadData2
        );

    -- Immediate Extender
    Extender_inst : extender_12_to_32
        port map (
            data_in  => i_Instruction(31 downto 20),
            sign_ext => '1',
            data_out => s_Extended_Imm
        );

    -- Mux for ALU's second operand
    ALUSrcMux_inst : my_mux2t1_N
        port map (
            i_S  => i_ALUSrc,
            i_D0 => s_ReadData2,
            i_D1 => s_Extended_Imm,
            o_O  => s_ALU_B
        );

    -- ALU
    ALU_inst : riscv_alu
        port map (
            i_A       => s_ReadData1,
            i_B       => s_ALU_B,
            i_ALU_Sel => i_ALU_Sel,
            o_F       => s_ALU_Result,
            o_Zero    => o_Zero
        );

    -- Data Memory
    DataMem_inst : mem
        port map (
            clk  => i_CLK,
            addr => s_ALU_Result(9 downto 0),
            data => s_ReadData2,
            we   => i_MemWrite,
            q    => s_Mem_Read_Data
        );

    -- Write Back Mux
    WriteBackMux_inst : my_mux2t1_N
        port map (
            i_S  => i_MemToReg,
            i_D0 => s_ALU_Result,
            i_D1 => s_Mem_Read_Data,
            o_O  => s_Write_Back_Data
        );

end structural;