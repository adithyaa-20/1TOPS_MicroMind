class c_1700798_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700798_6;
    c_1700798_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1x0z01z1xzzz101zz00z000zx11xzzzzxxzxxzxzxzxxxzzxxzxxxxzzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
