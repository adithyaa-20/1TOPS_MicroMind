class c_1702897_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702897_6;
    c_1702897_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xx10011zzx0z0z11010zzx0z00101zxzzxxzxzxxzxzxzzxzzzzxxzzzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
