class c_1703415_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703415_6;
    c_1703415_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x100z0z0xxz001z0x10xz111xz1z10xxxzzxxxzzxxzzxzxzxxxzzxxzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
