library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity receiver is
    port(
        din        : in  std_logic;                     -- serial input
        clk        : in  std_logic;                     -- clock
        reset      : in  std_logic;                     -- reset input
        data       : out std_logic_vector(6 downto 0);  -- parallel output
        err        : out std_logic;                     -- error flag
        data_valid : out std_logic                      -- valid data flag
    );
end receiver;

architecture rtl of receiver is

    signal counter            : unsigned(3 downto 0) := "0000"; -- counts 0 to 9
    signal shift_register     : std_logic_vector(6 downto 0) := (others => '0'); -- stores data bits
    signal parity_bit_calc    : std_logic := '0'; -- calculated parity
    signal parity_bit_compare : std_logic := '0'; -- parity match check

begin

    process(clk)
        variable parity_cmp_var : std_logic;
    begin
        if rising_edge(clk) then

            if reset = '1' then
                counter            <= (others => '0');
                shift_register     <= (others => '0');
                parity_bit_calc    <= '0';
                parity_bit_compare <= '0';
                err                <= '0';
                data_valid         <= '0';

            elsif counter = "0000" then
                if din = '1' then
                    counter <= counter + 1;
                end if;
					 
            elsif counter >= "0001" and counter <= "0111" then
                shift_register(to_integer(counter)-1) <= din;
                counter <= counter + 1;

            elsif counter = "1000" then
                parity_bit_calc <= shift_register(0) xor shift_register(1) xor shift_register(2) xor 
                                   shift_register(3) xor shift_register(4) xor shift_register(5) xor shift_register(6);
                                   
                parity_cmp_var := din xnor
                                  (shift_register(0) xor shift_register(1) xor shift_register(2) xor
                                   shift_register(3) xor shift_register(4) xor shift_register(5) xor
                                   shift_register(6));

                parity_bit_compare <= parity_cmp_var;
                counter <= counter + 1;

            elsif counter = "1001" then
                if (parity_bit_compare = '0') or (din = '0') then
                    err        <= '1';
                    data_valid <= '0';
                else
                    err        <= '0';
                    data       <= shift_register;
                    data_valid <= '1';
                end if;

                counter <= (others => '0');
            end if;

        end if;
    end process;

end rtl;
