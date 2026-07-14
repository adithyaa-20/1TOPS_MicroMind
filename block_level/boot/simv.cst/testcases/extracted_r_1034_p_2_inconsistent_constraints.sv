class c_1034_2;
    rand bit[31:0] araddr; // rand_mode = ON 

    constraint in_range_c_this    // (constraint_mode = ON) (boot_sequenceitem.sv:33)
    {
       ((araddr[31:12]) == 20'h0);
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (boot_seq.sv:113)
    {
       ((araddr[31:12]) != 20'h0);
    }
endclass

program p_1034_2;
    c_1034_2 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1zxxxx01zz1x1zzxxz0x00x1z11zzxzzxxzxxxxzzzzxxzxxzzzzxxxzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
