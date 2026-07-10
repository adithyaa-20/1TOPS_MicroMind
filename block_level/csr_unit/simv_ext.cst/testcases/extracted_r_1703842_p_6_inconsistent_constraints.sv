class c_1703842_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703842_6;
    c_1703842_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001zz0z00z1z1x1z101z1zxxxz0x0z0zxxzxzzzxzzzzxxxzxxxzxxzzzzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
