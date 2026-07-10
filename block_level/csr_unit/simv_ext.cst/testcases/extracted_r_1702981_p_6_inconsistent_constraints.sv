class c_1702981_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702981_6;
    c_1702981_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xx01xz1zz0x1001x0x1xx0x0z1110zzzzzzxzxzzzzzzzxzzzzxxzzzxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
