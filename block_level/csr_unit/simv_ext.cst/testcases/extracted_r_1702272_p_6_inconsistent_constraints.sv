class c_1702272_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702272_6;
    c_1702272_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx00x1001x00z0zz0z000z0xz1z10xxzzzzzxxzzzxxxxxxxzzzxzzxxxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
