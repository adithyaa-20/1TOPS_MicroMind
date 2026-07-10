class c_1701732_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701732_6;
    c_1701732_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zz1xz0x00z1z011z0xx10x0z00z1zzzzzxxxxxzxzzzzxxzxzzxzzzxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
