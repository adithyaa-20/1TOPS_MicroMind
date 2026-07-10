class c_1702841_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702841_6;
    c_1702841_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0z1x011x1x1z0zzz11z00xx10z1xzxzxxxzxzxzzxzxxxzzzzzxzzzxxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
