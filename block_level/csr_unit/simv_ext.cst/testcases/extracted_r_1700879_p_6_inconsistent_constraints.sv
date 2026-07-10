class c_1700879_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700879_6;
    c_1700879_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x001xxx00z1xxxzx0z0xz110x1z1zzxxxzxzzzzzxxxxxzzzzzzzxzzxzxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
