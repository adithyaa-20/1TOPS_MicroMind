class c_1702666_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702666_6;
    c_1702666_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1x110zzx000xzx1x0xxz1z0zzx1xzzzxxzzzxzxzxxxxzzxzxxzxzzxzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
