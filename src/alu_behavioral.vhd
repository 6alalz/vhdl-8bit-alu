-- 8-bit ALU - behavioral description
-- One process with a case statement, one line per opcode.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu_behavioral is
  port (
    a      : in  std_logic_vector(7 downto 0);
    b      : in  std_logic_vector(7 downto 0);
    cin    : in  std_logic;
    opcode : in  std_logic_vector(3 downto 0);   -- "sel" in table 1
    y      : out std_logic_vector(7 downto 0)
  );
end entity alu_behavioral;

architecture behavioral of alu_behavioral is
begin
  process (a, b, cin, opcode)
    variable ua, ub : unsigned(7 downto 0);
  begin
    ua := unsigned(a);
    ub := unsigned(b);
    case opcode is
      -- ---------------- Arithmetic unit ----------------
      when "0000" => y <= a;                                  -- transfer a
      when "0001" => y <= std_logic_vector(ua + 1);           -- increment a
      when "0010" => y <= std_logic_vector(ua - 1);           -- decrement a
      when "0011" => y <= b;                                  -- transfer b
      when "0100" => y <= std_logic_vector(ub + 1);           -- increment b
      when "0101" => y <= std_logic_vector(ub - 1);           -- decrement b
      when "0110" => y <= std_logic_vector(ua + ub);          -- add a and b
      when "0111" => if cin = '1' then                        -- add a, b with carry
                       y <= std_logic_vector(ua + ub + 1);
                     else
                       y <= std_logic_vector(ua + ub);
                     end if;
      -- ---------------- Logic unit ---------------------
      when "1000" => y <= not a;                              -- complement a
      when "1001" => y <= not b;                              -- complement b
      when "1010" => y <= a and b;                            -- AND
      when "1011" => y <= a or b;                             -- OR
      when "1100" => y <= a nand b;                           -- NAND
      when "1101" => y <= a nor b;                            -- NOR
      when "1110" => y <= a xor b;                            -- XOR
      when others => y <= a xnor b;                           -- "1111" XNOR
    end case;
  end process;
end architecture behavioral;
