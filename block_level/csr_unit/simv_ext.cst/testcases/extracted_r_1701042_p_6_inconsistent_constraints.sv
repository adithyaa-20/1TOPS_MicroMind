class c_1701042_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701042_6;
    c_1701042_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z11zz1x10101z0zzxx11zx0zxx001x1zxxzxxxzzzzxxzzxzxzxxzzzzzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
