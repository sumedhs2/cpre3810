library IEEE;
use IEEE.std_logic_1164.all;

entity right_shifter_32 is
    generic (N : integer := 32);
    port (
        i_A     : in  std_logic_vector(N-1 downto 0);
        i_Shamt : in  std_logic_vector(4 downto 0);
        i_SRA   : in  std_logic; -- 1 for arithmetic, 0 for logical
        o_O     : out std_logic_vector(N-1 downto 0)
    );
end entity right_shifter_32;

architecture structural of right_shifter_32 is
    -- Uses the N-bit MUX you provided
    component my_mux2t1_N is
        generic(N : integer := 32);
        port(i_S : in std_logic;
             i_D0 : in std_logic_vector(N-1 downto 0);
             i_D1 : in std_logic_vector(N-1 downto 0);
             o_O : out std_logic_vector(N-1 downto 0));
    end component;

    -- s_stageX_in is the shifted version, s_stageX_out is the MUX output
    signal s_stage0_in, s_stage1_in, s_stage2_in, s_stage3_in, s_stage4_in : std_logic_vector(N-1 downto 0);
    signal s_stage0_out, s_stage1_out, s_stage2_out, s_stage3_out          : std_logic_vector(N-1 downto 0);
    signal s_fill_bit : std_logic;

begin
    -- Fill bit is '0' for logical (SRL) or the sign bit for arithmetic (SRA)
    s_fill_bit <= i_A(N-1) when i_SRA = '1' else '0';

    -- Stage 0: Shift by 1 (controlled by Shamt(0))
    s_stage0_in(N-1) <= s_fill_bit;
    s_stage0_in(N-2 downto 0) <= i_A(N-1 downto 1);
    mux_stage0: my_mux2t1_N
        port map (i_S => i_Shamt(0), i_D0 => i_A, i_D1 => s_stage0_in, o_O => s_stage0_out);

    -- Stage 1: Shift by 2 (controlled by Shamt(1))
    s_stage1_in(N-1 downto N-2) <= (others => s_fill_bit);
    s_stage1_in(N-3 downto 0) <= s_stage0_out(N-1 downto 2);
    mux_stage1: my_mux2t1_N
        port map (i_S => i_Shamt(1), i_D0 => s_stage0_out, i_D1 => s_stage1_in, o_O => s_stage1_out);

    -- Stage 2: Shift by 4 (controlled by Shamt(2))
    s_stage2_in(N-1 downto N-4) <= (others => s_fill_bit);
    s_stage2_in(N-5 downto 0) <= s_stage1_out(N-1 downto 4);
    mux_stage2: my_mux2t1_N
        port map (i_S => i_Shamt(2), i_D0 => s_stage1_out, i_D1 => s_stage2_in, o_O => s_stage2_out);

    -- Stage 3: Shift by 8 (controlled by Shamt(3))
    s_stage3_in(N-1 downto N-8) <= (others => s_fill_bit);
    s_stage3_in(N-9 downto 0) <= s_stage2_out(N-1 downto 8);
    mux_stage3: my_mux2t1_N
        port map (i_S => i_Shamt(3), i_D0 => s_stage2_out, i_D1 => s_stage3_in, o_O => s_stage3_out);

    -- Stage 4: Shift by 16 (controlled by Shamt(4))
    s_stage4_in(N-1 downto N-16) <= (others => s_fill_bit);
    s_stage4_in(N-17 downto 0) <= s_stage3_out(N-1 downto 16);
    mux_stage4: my_mux2t1_N
        port map (i_S => i_Shamt(4), i_D0 => s_stage3_out, i_D1 => s_stage4_in, o_O => o_O);

end architecture structural;