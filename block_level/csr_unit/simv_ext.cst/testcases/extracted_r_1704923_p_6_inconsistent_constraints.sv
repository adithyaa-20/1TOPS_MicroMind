class c_1704923_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704923_6;
    c_1704923_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xz1z01z00z1zx1010zz00zz1zxzxz0zxxzzxzxxzzxxzzxzzxxxxxxzxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
