class c_1701425_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701425_6;
    c_1701425_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzxz1110001z0xx000x10xz111xzz11zzzzxxzzxzzzzxxxxzzxzzzzxzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
