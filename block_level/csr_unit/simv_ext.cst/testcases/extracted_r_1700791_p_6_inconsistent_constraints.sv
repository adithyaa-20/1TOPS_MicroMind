class c_1700791_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700791_6;
    c_1700791_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zz00zzz1101z0z0xzxz0zx101z010zxxxxzzzxzzxzzxzzxzzxzzzzxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
