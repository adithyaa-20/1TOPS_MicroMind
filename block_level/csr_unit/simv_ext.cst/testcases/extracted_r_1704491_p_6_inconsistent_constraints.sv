class c_1704491_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704491_6;
    c_1704491_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10101z01110zz0x1xx1x01x0010x0z0zzxzzzzzxxxzzzxzzxzxxzzzzzxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
