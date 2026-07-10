class c_1701242_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701242_6;
    c_1701242_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0z10x011xz011zx0x11z101xz101x0zxzzxzzxzzzxzxzxxzxzxzzzzxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
