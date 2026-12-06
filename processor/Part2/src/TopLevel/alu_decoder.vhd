library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
-- This exists only because Quartus needs it. Otherwise all fuctionality is in Control_logic.vhd
entity alu_decoder is
    port (
        i_ALUOp       : in  std_logic_vector(1 downto 0);
        i_Funct3      : in  std_logic_vector(2 downto 0);
        i_Funct7_bit5 : in  std_logic;
        o_ALU_Control : out std_logic_vector(3 downto 0)
    );
end entity alu_decoder;

architecture behavioral of alu_decoder is


    constant ALU_ADD : std_logic_vector(3 downto 0) := "0000";
    constant ALU_SUB : std_logic_vector(3 downto 0) := "0001";
    constant ALU_SLT : std_logic_vector(3 downto 0) := "0010";
    constant ALU_AND : std_logic_vector(3 downto 0) := "0011";
    constant ALU_OR  : std_logic_vector(3 downto 0) := "0100";
    constant ALU_XOR : std_logic_vector(3 downto 0) := "0101";

    constant ALU_SLL : std_logic_vector(3 downto 0) := "0111";
    constant ALU_SRL : std_logic_vector(3 downto 0) := "1000";
    constant ALU_SRA : std_logic_vector(3 downto 0) := "1001";
    constant ALU_SLTU : std_logic_vector(3 downto 0) := "1010";
    
begin

    process(i_ALUOp, i_Funct3, i_Funct7_bit5)
    begin

        o_ALU_Control <= ALU_ADD;

        case i_ALUOp is

            when "00" =>
                o_ALU_Control <= ALU_ADD;


            when "01" =>
                if (i_Funct3 = "000" or i_Funct3 = "001") then -- BEQ, BNE
                    o_ALU_Control <= ALU_SUB;
                elsif (i_Funct3 = "100" or i_Funct3 = "101") then -- BLT, BGE
                    o_ALU_Control <= ALU_SLT;
                elsif (i_Funct3 = "110" or i_Funct3 = "111") then -- BLTU, BGEU
       			o_ALU_Control <= ALU_SLTU;    
                else
                    o_ALU_Control <= (others => '0'); 
                end if;


            when "10" =>
                case i_Funct3 is
                    when "000" => -- ADD / SUB
                        if i_Funct7_bit5 = '1' then
                            o_ALU_Control <= ALU_SUB;
                        else
                            o_ALU_Control <= ALU_ADD;
                        end if;
                    when "010" => -- SLT
                        o_ALU_Control <= ALU_SLT;
                    when "011" => -- SLTU
            		o_ALU_Control <= ALU_SLTU;
                    when "111" => -- AND
                        o_ALU_Control <= ALU_AND;
                    when "110" => -- OR
                        o_ALU_Control <= ALU_OR;
                    when "100" => -- XOR
                        o_ALU_Control <= ALU_XOR;
                    when "001" => -- SLL
                        o_ALU_Control <= ALU_SLL;
                    when "101" => -- SRL / SRA
                        if i_Funct7_bit5 = '1' then
                            o_ALU_Control <= ALU_SRA;
                        else
                            o_ALU_Control <= ALU_SRL;
                        end if;
                    when others =>
                        o_ALU_Control <= (others => '0');
                end case;


            when "11" =>
                case i_Funct3 is
                    when "000" => -- ADDI
                        o_ALU_Control <= ALU_ADD;
                    when "010" => -- SLTI
                        o_ALU_Control <= ALU_SLT;
                    when "011" => -- SLTIU
            		o_ALU_Control <= ALU_SLTU;
                    when "111" => -- ANDI
                        o_ALU_Control <= ALU_AND;
                    when "110" => -- ORI
                        o_ALU_Control <= ALU_OR;
                    when "100" => -- XORI
                        o_ALU_Control <= ALU_XOR;
                    when "001" => -- SLLI
                        o_ALU_Control <= ALU_SLL;
                    when "101" => -- SRLI / SRAI
                        if i_Funct7_bit5 = '1' then -- SRAI
                            o_ALU_Control <= ALU_SRA;
                        else -- SRLI
                            o_ALU_Control <= ALU_SRL;
                        end if;
                    when others =>
                        o_ALU_Control <= (others => '0'); 
                end case;


            when others =>
                o_ALU_Control <= (others => '0');
                
        end case;
    end process;

end architecture behavioral;
