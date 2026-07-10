class c_1703425_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703425_6;
    c_1703425_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx010z10z1xzxzz00xzzx000x1x00zzxzzzzxxzxzxzzzxxzxxzzxxzzxxxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
