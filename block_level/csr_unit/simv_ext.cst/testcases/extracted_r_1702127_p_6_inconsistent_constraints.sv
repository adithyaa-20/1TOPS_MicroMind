class c_1702127_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702127_6;
    c_1702127_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx0x011z01x0z1100x1011z0z1xzz00xxxxxxzxzxzxxxxzxzzxzzzzzzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
