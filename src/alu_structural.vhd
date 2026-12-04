-- 8-bit ALU - structural description
-- Three blocks (logic unit, arithmetic unit, 2-to-1 mux) and the top-level
-- entity that connects them with components and port map.

---------------------------------------------------------------------------
-- Logic unit
---------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity logic_unit is
  port (
    a, b : in  std_logic_vector(7 downto 0);
    sel  : in  std_logic_vector(2 downto 0);     -- opcode(2:0)
    x    : out std_logic_vector(7 downto 0)
  );
end entity logic_unit;

architecture dataflow of logic_unit is
begin
  with sel select
    x <= not a     when "000",
         not b     when "001",
         a and b   when "010",
         a or b    when "011",
         a nand b  when "100",
         a nor b   when "101",
         a xor b   when "110",
         a xnor b  when others;                   -- "111"
end architecture dataflow;

---------------------------------------------------------------------------
-- Arithmetic unit
---------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity arith_unit is
  port (
    a, b : in  std_logic_vector(7 downto 0);
    cin  : in  std_logic;
    sel  : in  std_logic_vector(2 downto 0);     -- opcode(2:0)
    x    : out std_logic_vector(7 downto 0)
  );
end entity arith_unit;

architecture dataflow of arith_unit is
  signal ua, ub, ucin : unsigned(7 downto 0);
begin
  ua   <= unsigned(a);
  ub   <= unsigned(b);
  ucin <= "0000000" & cin;                        -- cin extended to 8 bits

  with sel select
    x <= std_logic_vector(ua)             when "000",   -- transfer a
         std_logic_vector(ua + 1)         when "001",   -- increment a
         std_logic_vector(ua - 1)         when "010",   -- decrement a
         std_logic_vector(ub)             when "011",   -- transfer b
         std_logic_vector(ub + 1)         when "100",   -- increment b
         std_logic_vector(ub - 1)         when "101",   -- decrement b
         std_logic_vector(ua + ub)        when "110",   -- a + b
         std_logic_vector(ua + ub + ucin) when others;  -- a + b + cin
end architecture dataflow;

---------------------------------------------------------------------------
-- 2-to-1 multiplexer (8-bit)
---------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity mux2to1 is
  port (
    i0, i1 : in  std_logic_vector(7 downto 0);   -- i0 = arithmetic, i1 = logic
    s      : in  std_logic;                       -- opcode(3)
    y      : out std_logic_vector(7 downto 0)
  );
end entity mux2to1;

architecture dataflow of mux2to1 is
begin
  y <= i0 when s = '0' else i1;
end architecture dataflow;

---------------------------------------------------------------------------
-- Top level (structural ALU)
---------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity alu_structural is
  port (
    a      : in  std_logic_vector(7 downto 0);
    b      : in  std_logic_vector(7 downto 0);
    cin    : in  std_logic;
    opcode : in  std_logic_vector(3 downto 0);
    y      : out std_logic_vector(7 downto 0)
  );
end entity alu_structural;

architecture structural of alu_structural is
  component logic_unit is
    port (a, b : in  std_logic_vector(7 downto 0);
          sel  : in  std_logic_vector(2 downto 0);
          x    : out std_logic_vector(7 downto 0));
  end component;

  component arith_unit is
    port (a, b : in  std_logic_vector(7 downto 0);
          cin  : in  std_logic;
          sel  : in  std_logic_vector(2 downto 0);
          x    : out std_logic_vector(7 downto 0));
  end component;

  component mux2to1 is
    port (i0, i1 : in  std_logic_vector(7 downto 0);
          s      : in  std_logic;
          y      : out std_logic_vector(7 downto 0));
  end component;

  signal x_logic, x_arith : std_logic_vector(7 downto 0);   -- internal wires
begin
  U1_LOGIC : logic_unit port map (a => a, b => b,
                                  sel => opcode(2 downto 0), x => x_logic);

  U2_ARITH : arith_unit port map (a => a, b => b, cin => cin,
                                  sel => opcode(2 downto 0), x => x_arith);

  U3_MUX   : mux2to1    port map (i0 => x_arith, i1 => x_logic,
                                  s  => opcode(3),  y  => y);
end architecture structural;
