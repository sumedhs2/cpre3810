library IEEE;
use IEEE.std_logic_1164.all;

entity MyFirstRISCVDatapath is
    port (
        i_CLK       : in std_logic; i_RST : in std_logic; i_RegWrite  : in std_logic;
        i_nAdd_Sub  : in std_logic; i_ALUSrc : in std_logic;
        i_rs1_addr  : in std_logic_vector(4 downto 0); i_rs2_addr  : in std_logic_vector(4 downto 0);
        i_rd_addr   : in std_logic_vector(4 downto 0); i_Imm : in std_logic_vector(31 downto 0)
    );
end entity MyFirstRISCVDatapath;

architecture structural of MyFirstRISCVDatapath is
    component register_file is port (i_CLK : in std_logic;
	i_RST : in std_logic;
	i_RegWrite : in std_logic;
	i_rs1_addr : in std_logic_vector(4 downto 0);
	i_rs2_addr : in std_logic_vector(4 downto 0);
	i_rd_addr : in std_logic_vector(4 downto 0);
	i_WriteData : in std_logic_vector(31 downto 0);
	o_ReadData1 : out std_logic_vector(31 downto 0);
	o_ReadData2 : out std_logic_vector(31 downto 0));
	end component;
    component ALU is port (i_A : in std_logic_vector(31 downto 0);
	i_B : in std_logic_vector(31 downto 0);
	i_Imm : in std_logic_vector(31 downto 0);
	i_nAdd_Sub : in std_logic;
	i_ALUSrc : in std_logic;
	o_Result : out std_logic_vector(31 downto 0));
	end component;
    signal s_ReadData1, s_ReadData2,s_ALU_Result : std_logic_vector(31 downto 0);
begin
    REG_FILE_INST: register_file port map (i_CLK => i_CLK,
	i_RST => i_RST,
	i_RegWrite => i_RegWrite,
	i_rs1_addr => i_rs1_addr,
	i_rs2_addr => i_rs2_addr,
	i_rd_addr => i_rd_addr,
	i_WriteData => s_ALU_Result,
	o_ReadData1 => s_ReadData1, 
	o_ReadData2 => s_ReadData2);
    ALU_INST: ALU port map (i_A => s_ReadData1,
	i_B => s_ReadData2,
	i_Imm => i_Imm,
	i_nAdd_Sub => i_nAdd_Sub,
	i_ALUSrc => i_ALUSrc,
	o_Result => s_ALU_Result);
end architecture structural;