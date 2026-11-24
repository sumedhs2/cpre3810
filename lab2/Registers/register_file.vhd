library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity register_file is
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
end register_file;

architecture structural of register_file is


  component Register_N is
    generic(N : integer := 32);
    port(i_CLK : in std_logic; i_RST : in std_logic; i_WE : in std_logic;
         i_D   : in std_logic_vector(N-1 downto 0);
         o_Q   : out std_logic_vector(N-1 downto 0));
  end component;

  component decoder_5_to_32 is
    port(i_A  : in  std_logic_vector(4 downto 0);
         i_EN : in  std_logic;
         o_Y  : out std_logic_vector(31 downto 0));
  end component;


  component mux_32_to_1_32b is
    port(i_D   : in  std_logic_vector(1023 downto 0);
         i_SEL : in  std_logic_vector(4 downto 0);
         o_Y   : out std_logic_vector(31 downto 0));
  end component;


  type bus32_t is array (0 to 31) of std_logic_vector(31 downto 0);
  signal s_reg_outputs     : bus32_t;
  signal s_mux_inputs      : std_logic_vector(1023 downto 0); 
  signal s_decoder_out     : std_logic_vector(31 downto 0);
  signal s_write_enables   : std_logic_vector(31 downto 0);
  constant C_ZERO          : std_logic_vector(31 downto 0) := (others => '0');

begin


  WRITE_DECODER: decoder_5_to_32
    port map(i_A => i_rd_addr, i_EN => i_RegWrite, o_Y => s_decoder_out);


  G_REGISTERS: for i in 0 to 31 generate
    s_write_enables(i) <= s_decoder_out(i) when i /= 0 else '0';
    REG_I: Register_N
      port map(i_CLK => i_CLK, i_RST => i_RST, i_WE => s_write_enables(i),
               i_D   => i_WriteData, o_Q   => s_reg_outputs(i));
  end generate G_REGISTERS;




  s_reg_outputs(0) <= C_ZERO;


  G_FLATTEN: for i in 0 to 31 generate
    s_mux_inputs((i*32)+31 downto i*32) <= s_reg_outputs(i);
  end generate G_FLATTEN;


  READ_MUX1: mux_32_to_1_32b
    port map(i_D => s_mux_inputs, i_SEL => i_rs1_addr, o_Y => o_ReadData1);

  READ_MUX2: mux_32_to_1_32b
    port map(i_D => s_mux_inputs, i_SEL => i_rs2_addr, o_Y => o_ReadData2);

end structural;
