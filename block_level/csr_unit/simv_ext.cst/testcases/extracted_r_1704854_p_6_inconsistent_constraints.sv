class c_1704854_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704854_6;
    c_1704854_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1xxx101xz100x010zx1x011z0zz011xxxzxzxzzxzxzxzzzzxxzzzzxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
