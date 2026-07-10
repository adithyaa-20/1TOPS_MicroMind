class c_1701635_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701635_6;
    c_1701635_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1000z11zxx1zzxzxz01zxx1xz10xzzxxzxzzzxzxzzzzxzxxxzxxxzxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
