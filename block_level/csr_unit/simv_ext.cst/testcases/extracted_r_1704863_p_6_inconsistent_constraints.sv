class c_1704863_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704863_6;
    c_1704863_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11111x0xz0x0xz0xx0x0100zzzx0101zxzzzzzzzxzzzzzxxzxxxzxxzxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
