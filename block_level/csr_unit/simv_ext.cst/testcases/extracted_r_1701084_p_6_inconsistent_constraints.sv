class c_1701084_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701084_6;
    c_1701084_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxz0x1xx110x1xxx0z0xz01110zz01zxxxxxzxxzzzxzzzxxxzzxzzxzxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
