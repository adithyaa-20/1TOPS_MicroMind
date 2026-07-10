class c_1702721_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702721_6;
    c_1702721_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx1zzx111zx0100z0xxxzzz1zxzzx11zxxxxxzxxxxxxxzxxxxxxzxxxzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
