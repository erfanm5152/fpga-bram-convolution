library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use IEEE.numeric_std.all;

entity bram_multiplier is
    Port ( 
        clk : in  STD_LOGIC;
        Addr_bram   : out std_logic_vector(15 downto 0);
        EN_bram     : out STD_LOGIC := '0';
        dout_bram   : in  std_logic_vector(31 downto 0);
        RST_bram    : out STD_LOGIC := '1';
        din_bram    : out std_logic_vector(31 downto 0);
        WEB_bram    : out std_logic_vector(3 downto 0);
        Done        : out STD_LOGIC := '0';
        Start       : in  STD_LOGIC
    );
end bram_multiplier;

architecture Behavioral of bram_multiplier is
   
    constant MATRIX_SIZE : integer := 6;
    constant KERNEL_SIZE : integer := 3;
    constant RESULT_SIZE : integer := 1+ MATRIX_SIZE - KERNEL_SIZE;
    
    type state_type is (IDLE, SET_READ_KERNEL_ADDR, READ_KERNEL, SET_READ_MATRIX_PART_ADDR, READ_MATRIX_PART, COMPUTE, SET_WRITE_RESULT_ADDR, WRITE_RESULT, FINISH);
    signal state : state_type := IDLE;
    
    type kernel_type is array (0 to KERNEL_SIZE-1, 0 to KERNEL_SIZE-1) of integer;
    type matrix_part_type is array (0 to KERNEL_SIZE-1, 0 to KERNEL_SIZE-1) of integer;
    type result_type is array (0 to RESULT_SIZE-1, 0 to RESULT_SIZE-1) of integer;
    
    signal kernel : kernel_type;
    signal matrix_part : matrix_part_type;
    signal result : result_type := (others => (others => 0));
    
    signal row, col : integer := 0;
    signal kernel_row, kernel_col : integer := 0;
    signal result_row, result_col : integer := 0;
    
    signal adr_s : std_logic_vector(15 downto 0) :=  (others => '0');
    signal WEB_S : std_logic_vector(3 downto 0):= (others => '0');
    
begin
    Addr_bram <= adr_s ;
    RST_bram <= '0';
    EN_bram <= '1';
    WEB_bram <= WEB_S;
    
    process(clk)
        variable sum : integer := 0;
        variable cnt : integer := 0;
        variable row_v, col_v : integer := 0;
    begin
        if rising_edge(clk) then
            case state is
                when IDLE =>
                    if Start = '1' then
                        state <= SET_READ_KERNEL_ADDR;
                        row <= 0;
                        col <= 0;
                        kernel_row <= 0;
                        kernel_col <= 0;
                        result_row <= 0;
                        result_col <= 0;
                        Done <= '0';
                        WEB_S <= "0000";
                        adr_s <= (others => '0');
                    end if;
                when SET_READ_KERNEL_ADDR =>
                    adr_s <= std_logic_vector(to_unsigned(MATRIX_SIZE * MATRIX_SIZE * 4 + kernel_row * KERNEL_SIZE * 4 + kernel_col * 4, 16));
                    WEB_S <= "0000";
                    if cnt = 1 then
                        state <= READ_KERNEL;
                    else
                        state <= SET_READ_KERNEL_ADDR;
                        cnt := cnt+1;
                    end if;
                
               when READ_KERNEL =>
                    kernel(kernel_row, kernel_col) <= to_integer(signed(dout_bram));
                    cnt := 0;
                    if kernel_col = KERNEL_SIZE - 1 then
                        kernel_col <= 0;
                        if kernel_row = KERNEL_SIZE - 1 then
                            kernel_row <= 0;
                            state <= SET_READ_MATRIX_PART_ADDR;
                            WEB_S <= "0000";
                        else
                            kernel_row <= kernel_row + 1;
                            state <= SET_READ_KERNEL_ADDR;
                        end if;
                    else
                        kernel_col <= kernel_col + 1;
                        state <= SET_READ_KERNEL_ADDR;
                    end if;
                
                when SET_READ_MATRIX_PART_ADDR =>
                    adr_s <= std_logic_vector(to_unsigned((row + kernel_row) * MATRIX_SIZE * 4 + (col + kernel_col)* 4 , 16));
                    WEB_S <= "0000";
                    if cnt = 1 then
                        state <= READ_MATRIX_PART;
                    else
                        state <= SET_READ_MATRIX_PART_ADDR;
                        cnt := cnt + 1;
                    end if;
                
                when READ_MATRIX_PART =>
                    matrix_part(kernel_row, kernel_col) <= to_integer(signed(dout_bram));
                    cnt :=0;
                    if kernel_col = KERNEL_SIZE - 1 then
                        kernel_col <= 0;
                        if kernel_row = KERNEL_SIZE - 1 then
                            kernel_row <= 0;
                            state <= COMPUTE;
                        else
                            kernel_row <= kernel_row + 1;
                            state <= SET_READ_MATRIX_PART_ADDR;
                        end if;
                    else
                        kernel_col <= kernel_col + 1;
                        state <= SET_READ_MATRIX_PART_ADDR;
                    end if;
                    
                when COMPUTE =>
                    sum := 0;
                    for i in 0 to KERNEL_SIZE - 1 loop
                        for j in 0 to KERNEL_SIZE - 1 loop
                            sum := sum + matrix_part(i, j) * kernel(i, j);
                        end loop;
                    end loop;
                    result(result_row, result_col) <= sum;
                    adr_s <= std_logic_vector(to_unsigned(MATRIX_SIZE * MATRIX_SIZE * 4 + KERNEL_SIZE * KERNEL_SIZE * 4 + result_row * RESULT_SIZE * 4 + result_col* 4, 16));
                    din_bram <= std_logic_vector(to_signed(sum, 32));
                    state <= SET_WRITE_RESULT_ADDR;
                    WEB_S <= "0000";
                
                when SET_WRITE_RESULT_ADDR =>
                    adr_s <= std_logic_vector(to_unsigned(MATRIX_SIZE * MATRIX_SIZE * 4 + KERNEL_SIZE * KERNEL_SIZE * 4 + result_row * RESULT_SIZE * 4 + result_col * 4, 16));
                    WEB_S <= "1111";
--                    if cnt = 1 then
                        state <= WRITE_RESULT;
--                    else
--                        state <= SET_WRITE_RESULT_ADDR;
--                        cnt := cnt + 1;
--                    end if;
                    
                when WRITE_RESULT =>
                    din_bram <= std_logic_vector(to_signed(result(result_row, result_col), 32));
                    WEB_S <= "0000";
                    cnt := 0;
                    
                    if col = RESULT_SIZE - 1 then
                        col <= 0;
                        if row = RESULT_SIZE - 1 then
                            Done <= '1';
                            state <= FINISH;
                        else
                            row <= row + 1;
                            state <= SET_READ_MATRIX_PART_ADDR;
                        end if;
                    else
                        col <= col + 1;
                        state <= SET_READ_MATRIX_PART_ADDR;
                    end if;
                    
                    if result_col = RESULT_SIZE - 1 then
                        result_col <= 0;
                        if result_row = RESULT_SIZE - 1 then
                            result_row <= 0;
                        else
                            result_row <= result_row + 1;
                        end if;
                    else
                        result_col <= result_col + 1;
                    end if;
                
                when FINISH =>
                    state <= FINISH;
            end case;
        end if;
    end process;
    
end Behavioral;