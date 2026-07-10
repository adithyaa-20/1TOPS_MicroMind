class c_1703408_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703408_6;
    c_1703408_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x1z10z101100101z1z00z0110x1z00zzxxxxxzxxxzzzzxzzxzxzxxxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
