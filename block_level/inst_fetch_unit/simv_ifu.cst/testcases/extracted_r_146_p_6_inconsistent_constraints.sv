class c_146_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_146_6;
    c_146_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z00000x0zzzx1xx0zzxxx01xz1zzx0xzxzxzzxxxzzxxzxxxzxzxxzxzzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
