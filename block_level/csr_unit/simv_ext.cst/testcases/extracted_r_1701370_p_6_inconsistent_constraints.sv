class c_1701370_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701370_6;
    c_1701370_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xzz1zz100zxxz1z111x1xzx11zzxx0xxzzzzzxzzxzxzzzzzzzxxxxxxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
