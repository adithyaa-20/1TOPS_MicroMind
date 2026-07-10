class c_1704934_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704934_6;
    c_1704934_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01000xzz111z10z01xxxx10zzxz1x1x1zzzxxxzzzxzzxzxxxzzzzxxzxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
