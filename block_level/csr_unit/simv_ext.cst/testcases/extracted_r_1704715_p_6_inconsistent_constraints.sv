class c_1704715_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704715_6;
    c_1704715_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz11xxxz101x0x0001xz0z0z10xx11zxzzzxxzzzxxxzxxzxzzzzzxzzzxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
