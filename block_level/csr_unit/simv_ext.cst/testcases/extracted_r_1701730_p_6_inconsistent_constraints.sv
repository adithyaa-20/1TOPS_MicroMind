class c_1701730_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701730_6;
    c_1701730_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0x10zxx1zzzzxz01zz1x101z011xxzzzzzxxxzxzzxzzxxxxxxxxxxxxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
