class c_1702689_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702689_6;
    c_1702689_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100010zzxzx001z111zx0z1xz0xx1x1xzzzxxzzxzzzxxzxzzzxzxzxzzzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
