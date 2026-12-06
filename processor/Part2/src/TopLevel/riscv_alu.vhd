library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity riscv_alu is
    generic (N : integer := 32);
    port (
        i_A           : in  std_logic_vector(N-1 downto 0);
        i_B           : in  std_logic_vector(N-1 downto 0);
        i_ALU_Sel     : in  std_logic_vector(3 downto 0);
        o_F           : out std_logic_vector(N-1 downto 0); 
        o_Zero        : out std_logic
    );
end entity riscv_alu;

architecture structural of riscv_alu is


    component adder_subtractor is
        generic (N : positive := 32);
        port (i_A, i_B : in std_logic_vector(N-1 downto 0);
              i_nAdd_Sub : in std_logic;
              o_S : out std_logic_vector(N-1 downto 0);
              o_Cout : out std_logic);
    end component;

    component slt_32 is
        generic (N : integer := 32);
        port (i_A : in std_logic_vector(N-1 downto 0);
              i_B : in std_logic_vector(N-1 downto 0);
              o_F : out std_logic_vector(N-1 downto 0));
    end component;
component sltu_32 is
        generic (N : integer := 32);
        port (i_A : in std_logic_vector(N-1 downto 0);
              i_B : in std_logic_vector(N-1 downto 0);
              o_F : out std_logic_vector(N-1 downto 0));
    end component;
    component and_32 is
        generic (N : integer := 32);
        port (i_A : in std_logic_vector(N-1 downto 0);
              i_B : in std_logic_vector(N-1 downto 0);
              o_F : out std_logic_vector(N-1 downto 0));
    end component;

    component or_32 is
        generic (N : integer := 32);
        port (i_A : in std_logic_vector(N-1 downto 0);
              i_B : in std_logic_vector(N-1 downto 0);
              o_F : out std_logic_vector(N-1 downto 0));
    end component;

    component xor_32 is
        generic (N : integer := 32);
        port (i_A : in std_logic_vector(N-1 downto 0);
              i_B : in std_logic_vector(N-1 downto 0);
              o_F : out std_logic_vector(N-1 downto 0));
    end component;

    component nor_32 is
        generic (N : integer := 32);
        port (i_A : in std_logic_vector(N-1 downto 0);
              i_B : in std_logic_vector(N-1 downto 0);
              o_F : out std_logic_vector(N-1 downto 0));
    end component;

    component shifter_32 is
        generic (N : integer := 32);
        port (i_A     : in  std_logic_vector(N-1 downto 0);
              i_Shamt : in  std_logic_vector(4 downto 0); 
              i_SLL   : in  std_logic; 
              i_SRA   : in  std_logic;
              o_O     : out std_logic_vector(N-1 downto 0));
    end component;

    component zero_detector_32 is
        generic (N : integer := 32);
        port (i_A : in  std_logic_vector(N-1 downto 0);
              o_Z : out std_logic);
    end component;



    signal s_add_sub_res   : std_logic_vector(N-1 downto 0);
    signal s_slt_res       : std_logic_vector(N-1 downto 0);
    signal s_and_res       : std_logic_vector(N-1 downto 0);
    signal s_or_res        : std_logic_vector(N-1 downto 0);
    signal s_xor_res       : std_logic_vector(N-1 downto 0);
    signal s_nor_res       : std_logic_vector(N-1 downto 0);
    signal s_shift_res     : std_logic_vector(N-1 downto 0);
    signal s_final_result  : std_logic_vector(N-1 downto 0);


    signal s_nAdd_Sub      : std_logic;
    signal s_shift_SLL     : std_logic;
    signal s_shift_SRA     : std_logic;
    signal s_shamt         : std_logic_vector(4 downto 0);
    signal s_unused_cout   : std_logic;
    signal s_sltu_res : std_logic_vector(N-1 downto 0);

    constant ALU_ADD : std_logic_vector(3 downto 0) := "0000";
    constant ALU_SUB : std_logic_vector(3 downto 0) := "0001";
    constant ALU_SLT : std_logic_vector(3 downto 0) := "0010";
    constant ALU_AND : std_logic_vector(3 downto 0) := "0011";
    constant ALU_OR  : std_logic_vector(3 downto 0) := "0100";
    constant ALU_XOR : std_logic_vector(3 downto 0) := "0101";
    constant ALU_NOR : std_logic_vector(3 downto 0) := "0110";
    constant ALU_SLL : std_logic_vector(3 downto 0) := "0111";
    constant ALU_SRL : std_logic_vector(3 downto 0) := "1000";
    constant ALU_SRA : std_logic_vector(3 downto 0) := "1001";
    constant ALU_SLTU : std_logic_vector(3 downto 0) := "1010";


begin


    s_nAdd_Sub <= '1' when i_ALU_Sel = ALU_SUB else '0';
    s_shift_SLL <= '1' when i_ALU_Sel = ALU_SLL else '0';
    s_shift_SRA <= '1' when i_ALU_Sel = ALU_SRA else '0';


    s_shamt <= i_B(4 downto 0);


    AddSub_inst: adder_subtractor
        generic map (N => N)
        port map (
            i_A        => i_A,
            i_B        => i_B,
            i_nAdd_Sub => s_nAdd_Sub,
            o_S        => s_add_sub_res,
            o_Cout     => s_unused_cout
        );

    SLT_inst: slt_32
        generic map (N => N)
        port map (i_A => i_A, i_B => i_B, o_F => s_slt_res);

    AND_inst: and_32
        generic map (N => N)
        port map (i_A => i_A, i_B => i_B, o_F => s_and_res);

    OR_inst: or_32
        generic map (N => N)
        port map (i_A => i_A, i_B => i_B, o_F => s_or_res);

    XOR_inst: xor_32
        generic map (N => N)
        port map (i_A => i_A, i_B => i_B, o_F => s_xor_res);

    NOR_inst: nor_32
        generic map (N => N)
        port map (i_A => i_A, i_B => i_B, o_F => s_nor_res);

    Shifter_inst: shifter_32
        generic map (N => N)
        port map (
            i_A     => i_A,
            i_Shamt => s_shamt,
            i_SLL   => s_shift_SLL,
            i_SRA   => s_shift_SRA,
            o_O     => s_shift_res
        );
    SLTU_inst: sltu_32
	    generic map (N => N)
	    port map (i_A => i_A, i_B => i_B, o_F => s_sltu_res);


    with i_ALU_Sel select
        s_final_result <= s_add_sub_res when ALU_ADD,
                          s_add_sub_res when ALU_SUB,
                          s_slt_res     when ALU_SLT,
                          s_sltu_res    when ALU_SLTU,
                          s_and_res     when ALU_AND,
                          s_or_res      when ALU_OR,
                          s_xor_res     when ALU_XOR,
                          s_nor_res     when ALU_NOR,
                          s_shift_res   when ALU_SLL,
                          s_shift_res   when ALU_SRL, 
                          s_shift_res   when ALU_SRA,
                          (others => '0') when others; 


    o_F <= s_final_result;


    Zero_inst: zero_detector_32
        generic map (N => N)
        port map (
            i_A => s_final_result,
            o_Z => o_Zero
        );

end architecture structural;
