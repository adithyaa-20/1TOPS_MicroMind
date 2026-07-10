class c_1702473_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702473_6;
    c_1702473_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01xz1x01111xxzx0x10xzz1xx1x1100zzxxzzzzxzzzxzzxxxzxxzxxzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
