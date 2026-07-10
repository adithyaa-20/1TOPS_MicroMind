class c_1703551_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703551_6;
    c_1703551_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz00z11xz00z00xz00xx001z00z1zz1xxxxzxxxxzzxzzxxzxxxxxzzxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
