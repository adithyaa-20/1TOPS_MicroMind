class c_1700624_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700624_6;
    c_1700624_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000x1xxxzzzz00zzx1z0z1x11z10z1z1zxzzxzxxxzzxxxxzxxxxxzzzzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
