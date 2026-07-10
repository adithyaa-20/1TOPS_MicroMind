class c_1703792_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703792_6;
    c_1703792_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxxzxx01z0zzx1z0zz1x00010z0xx10zzxzzxxzzzxxxzzzzxxxxzxxxzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
