class c_1701525_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701525_6;
    c_1701525_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z001xx11xx1zx0010xz111zzx1xx1110xzxzzxxzzxxxzxzzxxzzzzxxxxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
