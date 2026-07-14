class c_142_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_142_6;
    c_142_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0111xz0z01z011z00zzxxzz1101z0z1xzzxxzxzzxxzxxxzxxzxzxzxxxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
