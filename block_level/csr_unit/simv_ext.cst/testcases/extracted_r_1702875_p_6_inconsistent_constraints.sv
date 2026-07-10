class c_1702875_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702875_6;
    c_1702875_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00001011xz1100z0xz1x011z0zz00000xzxzxxxxxxxzxzxzxxxzzzzxzxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
