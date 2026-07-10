class c_1700602_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700602_6;
    c_1700602_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1101zx1xxx01x1x0zzzz0xx1xxxz0zzxxxxxzxxzzxzzzzzxxxzzzxzxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
