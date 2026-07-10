class c_1703761_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703761_6;
    c_1703761_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1zx1001z0110x00100zz0x0xzxxz0xzxzzzxxzzzzxxxxzxxzxzzzzzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
