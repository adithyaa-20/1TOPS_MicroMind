class c_1703572_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703572_6;
    c_1703572_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101z11z100x1zzx100zzx01xzz0xxzzxxxzzzzxxxzxzzxxxzxxxxzzxzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
