class c_1700944_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700944_6;
    c_1700944_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zz0z01100100x00z0xz0xz01xxz0xzzzzzxzzxxzzzzxzzxxxzzxxxzxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
