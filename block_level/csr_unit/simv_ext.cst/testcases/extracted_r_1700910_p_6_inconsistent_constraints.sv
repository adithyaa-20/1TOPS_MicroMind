class c_1700910_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700910_6;
    c_1700910_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z011xzx1z0z0xx00z1zx01x100zxz0zxzxzzxzxxxzzxzzxxxzxzxzzzzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
