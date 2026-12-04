-- Self-checking testbench for both ALU versions.
-- Part 1: directed test (a = 5A, b = 0F, cin = 1) over all 16 opcodes, printed to the log.
-- Part 2: 16 opcodes x 12 values of a x 12 values of b x 2 values of cin = 4,608 cases,
--         each compared against an independent reference model (ref_alu).

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_alu is
end entity tb_alu;

architecture sim of tb_alu is
  signal a, b       : std_logic_vector(7 downto 0) := (others => '0');
  signal cin        : std_logic := '0';
  signal opcode     : std_logic_vector(3 downto 0) := (others => '0');
  signal y_beh      : std_logic_vector(7 downto 0);
  signal y_str      : std_logic_vector(7 downto 0);

  -- reference model (golden result) computed independently
  function ref_alu (ra, rb : std_logic_vector(7 downto 0);
                    rc : std_logic; op : std_logic_vector(3 downto 0))
           return std_logic_vector is
    variable ia, ib, ic, r : integer;
  begin
    ia := to_integer(unsigned(ra));
    ib := to_integer(unsigned(rb));
    if rc = '1' then ic := 1; else ic := 0; end if;
    case to_integer(unsigned(op)) is
      when 0  => r := ia;
      when 1  => r := ia + 1;
      when 2  => r := ia - 1;
      when 3  => r := ib;
      when 4  => r := ib + 1;
      when 5  => r := ib - 1;
      when 6  => r := ia + ib;
      when 7  => r := ia + ib + ic;
      when 8  => return not ra;
      when 9  => return not rb;
      when 10 => return ra and rb;
      when 11 => return ra or rb;
      when 12 => return not (ra and rb);
      when 13 => return not (ra or rb);
      when 14 => return ra xor rb;
      when others => return not (ra xor rb);
    end case;
    return std_logic_vector(to_unsigned((r + 256) mod 256, 8));   -- 8-bit wrap
  end function;

  function hex (v : std_logic_vector(7 downto 0)) return string is
    constant h : string(1 to 16) := "0123456789ABCDEF";
    variable n : integer := to_integer(unsigned(v));
  begin
    return h(n / 16 + 1) & h(n mod 16 + 1);
  end function;

  function bin (v : std_logic_vector) return string is
    variable s : string(1 to v'length);
    variable k : integer := 1;
  begin
    for i in v'range loop
      if v(i) = '1' then s(k) := '1'; else s(k) := '0'; end if;
      k := k + 1;
    end loop;
    return s;
  end function;

begin
  -- Units Under Test
  UUT_BEH : entity work.alu_behavioral(behavioral)
    port map (a => a, b => b, cin => cin, opcode => opcode, y => y_beh);

  UUT_STR : entity work.alu_structural(structural)
    port map (a => a, b => b, cin => cin, opcode => opcode, y => y_str);

  stim : process
    type int_arr is array (natural range <>) of integer;
    constant vals   : int_arr := (0, 1, 2, 15, 85, 90, 127, 128, 170, 200, 254, 255);
    variable errors : integer := 0;
    variable tests  : integer := 0;
    variable expv   : std_logic_vector(7 downto 0);
  begin
    -------------------- Part 1 : directed test --------------------
    report "===== Directed test : a = 5A (01011010), b = 0F (00001111), cin = 1 =====";
    a   <= x"5A";
    b   <= x"0F";
    cin <= '1';
    for op in 0 to 15 loop
      opcode <= std_logic_vector(to_unsigned(op, 4));
      wait for 10 ns;
      expv := ref_alu(a, b, cin, opcode);
      report "opcode=" & bin(opcode) &
             "  y_beh=" & bin(y_beh) & " (" & hex(y_beh) & ")" &
             "  y_str=" & bin(y_str) & " (" & hex(y_str) & ")" &
             "  expected=" & hex(expv);
    end loop;

    -------------------- Part 2 : full check -----------------------
    for op in 0 to 15 loop
      for i in vals'range loop
        for j in vals'range loop
          for c in 0 to 1 loop
            opcode <= std_logic_vector(to_unsigned(op, 4));
            a      <= std_logic_vector(to_unsigned(vals(i), 8));
            b      <= std_logic_vector(to_unsigned(vals(j), 8));
            if c = 1 then cin <= '1'; else cin <= '0'; end if;
            wait for 10 ns;
            expv  := ref_alu(a, b, cin, opcode);
            tests := tests + 1;
            if y_beh /= expv or y_str /= expv then
              errors := errors + 1;
              report "MISMATCH op=" & bin(opcode) & " a=" & hex(a) &
                     " b=" & hex(b) & " beh=" & hex(y_beh) &
                     " str=" & hex(y_str) & " exp=" & hex(expv)
                severity error;
            end if;
          end loop;
        end loop;
      end loop;
    end loop;

    report "===== Full check finished : " & integer'image(tests) &
           " test vectors, " & integer'image(errors) & " errors =====";
    if errors = 0 then
      report "ALL TESTS PASSED - behavioral and structural ALU are correct";
    end if;
    wait;
  end process;
end architecture sim;
