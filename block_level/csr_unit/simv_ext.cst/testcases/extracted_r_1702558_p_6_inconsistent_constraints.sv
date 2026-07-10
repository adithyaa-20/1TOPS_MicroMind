class c_1702558_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702558_6;
    c_1702558_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zxz01xz1xzz01xx1x10x1x1z111x10xxxzxxxxzxzzzzzzxzzxzzzzzzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
