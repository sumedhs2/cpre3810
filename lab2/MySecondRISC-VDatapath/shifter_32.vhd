library IEEE;
use IEEE.std_logic_1164.all;

entity shifter_32 is
    generic (N : integer := 32);
    port (
        i_A     : in  std_logic_vector(N-1 downto 0);
        i_Shamt : in  std_logic_vector(4 downto 0);
        i_SLL   : in  std_logic; -- 1 for SLL
        i_SRA   : in  std_logic; -- 1 for SRA (ignored if SLL=1)
        o_O     : out std_logic_vector(N-1 downto 0)
    );
end entity shifter_32;

architecture structural of shifter_32 is
    component right_shifter_32 is
        generic (N : integer := 32);
        port (
            i_A     : in  std_logic_vector(N-1 downto 0);
            i_Shamt : in  std_logic_vector(4 downto 0);
            i_SRA   : in  std_logic; 
            o_O     : out std_logic_vector(N-1 downto 0)
        );
    end component;

    signal s_A_reversed, s_O_reversed  : std_logic_vector(N-1 downto 0);
    signal s_shifter_in, s_shifter_out : std_logic_vector(N-1 downto 0);
    signal s_SRA_internal              : std_logic;

begin
    -- 1. Reverse input bits (for SLL)
    gen_reverse_in: for i in 0 to N-1 generate
        s_A_reversed(i) <= i_A(N-1-i);
    end generate;
    
    -- 2. Select input to the right shifter
    -- If SLL, use reversed input. Otherwise, use normal input.
    s_shifter_in <= s_A_reversed when i_SLL = '1' else i_A;
    
    -- 3. Control SRA
    -- If SLL, we must do a *logical* right shift, so SRA must be '0'.
    -- If not SLL, pass through the i_SRA control bit.
    s_SRA_internal <= i_SRA and (not i_SLL);
    
    -- 4. Instantiate the right shifter
    RightShifter_inst: right_shifter_32
        generic map (N => N)
        port map (
            i_A     => s_shifter_in,
            i_Shamt => i_Shamt,
            i_SRA   => s_SRA_internal,
            o_O     => s_shifter_out
        );
        
    -- 5. Reverse output bits (for SLL)
    gen_reverse_out: for i in 0 to N-1 generate
        s_O_reversed(i) <= s_shifter_out(N-1-i);
    end generate;
    
    -- 6. Select final output
    -- If SLL, use reversed output. Otherwise, use normal output.
    o_O <= s_O_reversed when i_SLL = '1' else s_shifter_out;

end architecture structural;