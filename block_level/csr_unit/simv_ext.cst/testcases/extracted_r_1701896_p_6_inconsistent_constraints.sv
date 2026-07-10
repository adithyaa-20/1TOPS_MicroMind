class c_1701896_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701896_6;
    c_1701896_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx000z1xzzx0xxxx1000x1z0zz00zx0xzzxzzxzzzzxzxzxxxxzzxzzzzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
