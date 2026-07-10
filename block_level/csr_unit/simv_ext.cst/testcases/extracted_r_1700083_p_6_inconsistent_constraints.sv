class c_1700083_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700083_6;
    c_1700083_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011x1z0xx101011zx0z1xz11z111x0z0zzzzxzxzzxxzzxxzzzzxzxzzxxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
