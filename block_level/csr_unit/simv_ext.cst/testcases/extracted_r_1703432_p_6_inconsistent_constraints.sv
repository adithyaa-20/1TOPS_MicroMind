class c_1703432_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703432_6;
    c_1703432_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x1z00101zxx11000z1z0z1z0x1z1zxzxxxxzxxxzzxxxzxxxzzzzxzzzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
