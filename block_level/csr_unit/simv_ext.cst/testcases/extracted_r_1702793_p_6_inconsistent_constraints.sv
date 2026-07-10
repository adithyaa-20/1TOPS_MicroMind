class c_1702793_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702793_6;
    c_1702793_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10x0x0zzxz11110011z1zz1000xx1x0zxzzzxzxzzxzxzzxxxxxzzzxzzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
