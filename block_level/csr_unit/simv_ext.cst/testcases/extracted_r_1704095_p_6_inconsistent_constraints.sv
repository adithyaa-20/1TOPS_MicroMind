class c_1704095_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704095_6;
    c_1704095_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1zzz11x00x0xz0xz11x0z1zzzxx101xxxxzzzxxzxzzxzxzzzxxxxzzzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
