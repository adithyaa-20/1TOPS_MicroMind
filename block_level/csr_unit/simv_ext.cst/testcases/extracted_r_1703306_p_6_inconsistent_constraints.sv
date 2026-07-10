class c_1703306_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703306_6;
    c_1703306_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1zxx1x10010xzzxz00zz1x1zxxz100zxxxzzxzxxxxxzzzxzxzzzxxxzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
